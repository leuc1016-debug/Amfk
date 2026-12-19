clear
clc
close all
% 针对老师设备的初始方法
% % 添加UQLab路径
uqlab_path = fullfile(fileparts(fileparts(mfilename('fullpath'))),'UQLab_Rel2.1.0');
addpath(genpath(uqlab_path));  % 使用genpath添加所有子文件夹
current_path = path;
try
    uqlab;  % 这会启动UQLab图形界面或命令行界面
    disp('UQLab初始化成功！');

    % 验证UQLab是否真的在工作
    if exist('uq_createInput', 'file')
        disp('✓ uq_createInput 现在可以识别了！');
    else
        disp('✗ UQLab可能仍未正确加载');
    end

catch ME
    disp('UQLab初始化失败:');
    disp(ME.message);
end
addpath(fullfile(fileparts(fileparts(mfilename('fullpath'))),'dace','dace'));

% %加载工具箱
% Legacy workstation-specific path omitted from the release copy.
% Legacy workstation-specific path omitted from the release copy.
% uqlab%检验工具箱是否安装成功

% Wall-clock accounting for this reproduction run (seconds).
% Start after toolbox initialization; stop before each result plot.
AB_TIMING.total_s = zeros(3, 1);
AB_TIMING.online_s = zeros(3, 1);
AB_TIMING.offline_s = zeros(3, 1);
AB_TIMING.phase_total_s = zeros(3, 5);
AB_TIMING.phase_online_s = zeros(3, 5);
ab_step_clock = tic;

% 矩形test set
dchi=0.002;ds=0.002;
alltest_chi=[0.1,0.102,0.104,0.105,0.106:dchi:0.40];alltest_f=0.1:ds:0.5;
[techi,tef]=meshgrid(alltest_chi,alltest_f);
alltest_para(:,1)=reshape(techi,[],1);
alltest_para(:,2)=reshape(tef,[],1);
xa=0.1;xb=0.4;ya=0.1;yb=0.5;
Z=[xa,xb,ya,yb];

%确定边界下的测试点
alltrain_chi=[0.4;0.25;0.15;0.12;0.105];findL=[0.125;0.16875;0.275;0.375;0.475];findR=1-findL;
bL=findL;bR=findR;

test_chi=alltest_chi(find(alltest_chi<=max(alltrain_chi)&alltest_chi>=min(alltrain_chi)));
L=interp1(alltrain_chi,bL,test_chi,'pchip');
R=interp1(alltrain_chi,bR,test_chi,'pchip');
%选择test_para
test_para=[];
alltest_f=round(alltest_f,4);R=round(R,4);L=round(L,4);
for ik=1:length(test_chi)
    test_f=[];
    test_f=(alltest_f(find(alltest_f<=R(ik)&alltest_f>=L(ik))))';
    test_para=[test_para;test_chi(ik)*ones(length(test_f),1),test_f];
end
Alltest_para=test_para;
%边界和背景点的区别
%% global surrogate
dim=2;N=2;
xa=0.1;xb=0.4;ya=0.1;yb=0.5;
%-先在 give data上框定有效参数域
% 只考虑左右两端-未做0.5的分割
for m=[1:3,5]
    ab_phase_clock = tic;
    test_para=Alltest_para;
    name=['Inital_sparse0124' num2str(m)];sname=['Aim_data'];
    pre=load(name);A_trainall=pre.(sname);
    % 按前两列的值筛选唯一行
    [~, ia] = unique(A_trainall(:, 1:2), 'rows', 'stable');
    % 提取完整行
    A_trainall = A_trainall(ia, :);

    train=A_trainall;
    %na1=['name' num2str(m)];na=['C' num2str(m)];

    %选择有效区域
    if m==3
        %sfindf=[0.41-0.5];chi=0.14-0.37
        test_para(test_para(:,1) >= 0.14 & test_para(:,1) <= 0.37 & ...
            test_para(:,2) >= 0.41 & test_para(:,2) <= 0.5, :) = [];
    end
    if m==1||m==2
        %sfindf=[0.1-0.19];chi=0.24-0.37
        test_para(test_para(:,1) >= 0.24 & test_para(:,1) <= 0.37 & ...
            test_para(:,2) >= 0.1 & test_para(:,2) <= 0.19, :) = [];
    end

    %% gPC
    train_para=train(:,1:2);train_H=train(:,3);
    [test_H,Y_std,~,ab_prediction_s]=gPC_le_uq(train_para,train_H,Z,test_para);

    SUB_train_para=train_para;
    SUB_train_H=train_H;

    %     test_parar=test_para;test_parar(:,2)=1-test_parar(:,2);
    %     test_Hr=test_H;

    %% 存数据
    SC_SUM_TRAIN{m,1}=SUB_train_para;
    SC_SUM_TRAINH_H{m,1}=SUB_train_H;
    SC_TEST_PARA{m,1}=[test_para];
    SC_TEST_H{m,1}=[test_H];
    SC_TEST_uq{m,1}=Y_std*ones(length(test_H),1);
    SUM_TRAIN{m,1}=[train,m*ones(size(train,1),1)];
    AB_TIMING.phase_total_s(1,m) = toc(ab_phase_clock);
    AB_TIMING.phase_online_s(1,m) = ab_prediction_s;

end
SUM{1,1}=SC_SUM_TRAIN;
SUM{1,2}=SC_SUM_TRAINH_H;
SUM{1,3}=SC_TEST_PARA;
SUM{1,4}=SC_TEST_H;
SUM{1,5}=SC_TEST_uq;

%SC_TEST_PARA

% Computational time excludes plotting and the timing report itself.
AB_TIMING.total_s(1) = toc(ab_step_clock);
AB_TIMING.online_s(1) = sum(AB_TIMING.phase_online_s(1, :));
AB_TIMING.offline_s(1) = AB_TIMING.total_s(1) - AB_TIMING.online_s(1);
fprintf('Iteration 0: total = %.6f s, online = %.6f s, offline = %.6f s\n', ...
    AB_TIMING.total_s(1), AB_TIMING.online_s(1), AB_TIMING.offline_s(1));

ht_sc_AB3
set(gcf, 'Name', 'Initial iteration', 'NumberTitle', 'off');
title('Initial iteration', 'Interpreter', 'none');
% hold on
% ht_boundary
hold off