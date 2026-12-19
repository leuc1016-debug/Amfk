%为结构41做的特别的修改
function [SUM,SC_TEST_PARA, SC_TEST_H,SC_TEST_uq,phase_timing]=local0914_for2_41(Z,V, ...
    Mlabel,SC_TEST_PARA, SC_TEST_H,SUM_TRAIN,SC_TEST_uq, ...
    nk,SNmax,SUM,oriBK,E_diff,m_list)
%m_list = [4, 11, 36, 52, 63, 88, 521, 4110];
phase_timing = zeros(numel(m_list), 2); % Rows follow m_list; columns: total, online seconds.
mkj=1;
%SC_SUM_TRAIN=cell(8, 1);SC_SUM_TRAINH_H=cell(8, 1);%未加add41时
SC_SUM_TRAIN=cell(9, 1);SC_SUM_TRAINH_H=cell(9, 1);%加add41时
Noexist=cell(9,1);
 for m=Mlabel
    phase_clock = tic;
%     if nk==2
%         if m == 36
%             value = 0.4;
%         else
%             value = 0.46;
%         end
%         Z(2) = value;
%         V(1,1) = value;
%         V(1,2) = value;
%     end
% 
%     if nk==4
%         if m == 11
%             value = 0.35;
%         else
%             value = 0.46;
%         end
%         Z(2) = value;
%         V(1,1) = value;
%         V(1,2) = value;
%         if m == 88
%             value = 0.53;
%         else
%             value = 0.5;
%         end
%         Z(3) = value;
%         V(2,1) = value;
%         V(2,4) = value;
%     end

    %Step1:给定Z和要更新的测试点区域
    %Step2:加载库和历史的train以及test点
    Nmax=SNmax{mkj};mkj=mkj+1;
    %sa_data=['Data'  num2str(m) '_5.mat'];sa_data1=['data'  num2str(m)];
    sa_data=fullfile(fileparts(fileparts(mfilename('fullpath'))),'Data',['Data' num2str(m) '_5.mat']);sa_data1=['data'  num2str(m)];
    sumdata=load(sa_data);sumdata=sumdata.(sa_data1);
    km=find(m_list==m);
    %Train=SUM_TRAIN{km,1};Train=unique(Train,"rows");
    Train=SUM_TRAIN{km,1};Train=unique(Train,"rows");
    train_para=Train(:,1:2);train_H=Train(:,3);
    test_para= SC_TEST_PARA{km,1};test_H=SC_TEST_H{km,1};test_uq=SC_TEST_uq{km,1};
   
    %根据测试点，对备选背景点预备选择------------------------------------
    %再更改要求在test_para内的
    BK=oriBK;
    tolerance = 1e-10;
    BK = BK( ...
    BK(:,2) >= (min(test_para(:,2)) - tolerance) & ...
    BK(:,2) <= (max(test_para(:,2)) + tolerance), :);
    %Step3:局部更新去除部分测试点区域的无效域
    diff_idx=[];
    [noexist_points,se_sub_train_para, se_sub_train_H, sub_test_para, stest_H, stest_uq, diff_idx,below_threshold, above_threshold,prediction_seconds] = ...
    local_select0914_optimized(m, sumdata, train_para, train_H, test_para, test_uq, Z, V, Nmax, BK, E_diff,oriBK);
    %选择更新域并赋值配套出现
    test_para=round(test_para,4);sub_test_para=round(sub_test_para,4);
    [~,id1,id2] = intersect(test_para, sub_test_para,'row');
    if ~isempty(stest_H)
        test_H(id1) = stest_H(id2);
        test_uq(id1)=stest_uq(id2);
        % % 从local_select_add0914_optimized中得到被清理的f
        % if ~isempty(below_threshold)
        %     mask = test_para(:,2) <= max(below_threshold);
        %     test_para(mask,:) = [];
        %     test_uq(mask) = [];
        %     test_H(mask) =[];
        % end
        % 
        % if ~isempty(above_threshold)
        %     mask = test_para(:,2) >= min(above_threshold);
        %     test_para(mask,:) = [];
        %     test_uq(mask) = [];
        %     test_H(mask) =[];
        % end
    else
        %如果没有一个测试点被选中则该区域是无效域
        test_para(id1,:)=[];
        test_H(id1)=[];
        test_uq(id1)=[];
        sub_test_para=[];
    end
    SUB_train_para=[se_sub_train_para]; SUB_train_H=[se_sub_train_H];
    SC_SUM_TRAIN{km,1}=SUB_train_para;SC_SUM_TRAINH_H{km,1}=SUB_train_H;SC_TEST_PARA{km,1}=test_para;SC_TEST_H{km,1}=test_H;SC_TEST_uq{km,1}=test_uq;
    Noexist{km,1}=noexist_points;
% Iteration-only output: title(['sub' num2str(m)])
    clear Train
    phase_timing(km,:) = [toc(phase_clock), prediction_seconds];
end

SUM{end+1,1}=SC_SUM_TRAIN;SUM{end,2}=SC_SUM_TRAINH_H;SUM{end,3}=SC_TEST_PARA;SUM{end,4}=SC_TEST_H;SUM{end,5}=SC_TEST_uq;
SUM{end,6}=Noexist;

% %可以合并mad_63
% Iteration-only output: new_ht_sc_T0806

% Iteration-only output: new_ht_sc_T0806
% Iteration-only output: title(num2str(k));
% Iteration-only output: hold on;
% Iteration-only output: ht_T_boundary_new();
% Iteration-only output: hold off;

% % %子区域更新的画图
% new_ht_sc_T0806
% hold on
% ht_T_boundary
% % 画出平行四边形
% z_level = 10;     % 固定的 Z 坐标
% 
% % 闭合边框（重复第一个点）
% X = [V(2,:), V(2,1)];
% Y = [V(1,:), V(1,1)];
% Zt = z_level * ones(size(X));
% % 绘制边框
% plot3(X, Y, Zt, 'r-', 'LineWidth', 2);
% z_height=12;
% hold on 
% 
% fill3([Z(3), Z(4), Z(4), Z(3)], ...
%       [Z(1), Z(1), Z(2), Z(2)], ...
%       z_height * ones(1,4), ...
%       'k', ...              % 用黑色填充，后面会改成无填充
%       'FaceColor', 'none', ...
%       'EdgeColor', 'k', ...
%       'LineWidth', 1.5);
% 
% title([num2str(nk)])
% hold off
end