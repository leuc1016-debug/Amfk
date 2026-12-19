
%% 局部区域处理-add41 后

%k=3下，仍然是一整块的选点
% Chi_min = [0.24, 0.24, 0.24,0.24];
% Chi_max = [0.46, 0.46, 0.46,0.46];
% F_min = [0.2, 0.3, 0.395,0.5];
% F_max = [0.3, 0.4, 0.5,0.6];%0.36

Chi_min = [0.24, 0.24, 0.24,0.35,0.24,0.35];
Chi_max = [0.46, 0.35, 0.46,0.46,0.3,0.46];
F_min = [0.28, 0.44, 0.5,0.445,0.6,0.18];
F_max = [0.4, 0.5, 0.6,0.5,0.65,0.27];%0.36


% 准备背景点集
bk_dchi = 0.01; bk_ds = 0.01;
bk_chi = round(0.24:bk_dchi:0.46, 4);
bk_f = round(0.1:bk_ds:0.7, 4);
[Bk_f, Bk_chi] = meshgrid(bk_f, bk_chi);
BK = [Bk_chi(:), Bk_f(:)];

% 加载能量差异数据
%E_diff_data = load('H_diff1.mat');H_diff_11_41
%E_diff_data = load('H_diff_ture_iter1.mat');
%E_diff_data = load('H_diff_endstep1.mat');
E_diff_data = load('H_diff_iter1_0903.mat');
E_diff = E_diff_data.H_diff_processed(:);



%SUM_TRAIN{end+1}={};

% 处理每个局部区域%2,4有问题(4,41)暂不处理
for k = 1:6%1:6%1:4%1:6%[1,3,5]
    Z = [Chi_min(k); Chi_max(k); F_min(k); F_max(k)];
    %Z= [0.24,0.46,0.1,0.7];
    V = [Z(2)  Z(2) Z(1)  Z(1);
        Z(3) Z(4) Z(4) Z(3)];

    if k==1
        % Mlabel =[4,11,36,52,88,4110,41];
        
        Mlabel =[11,36,521,4,41];
         Nmax={3,10,8,20,18};% 最终的
        % Nmax={30,30,30,30,30};% 
    elseif k==2% 还有问题
        Mlabel =[52,63];
        Nmax={7,7};%原始的Nmax={5,9};
    elseif k==3
        Mlabel =[63,11,88];
        %Nmax={5,2,4};%107原始的
        Nmax={7,7,8};%{10,10,8};
        elseif k==4
       Mlabel =[52,63];
        Nmax={7,6};%原Nmax={10,10};f:0.42-0.5,chi:0.35-0.46
        elseif k==5
       Mlabel =[11,63];
        Nmax={5,8};
        elseif k==6
       Mlabel =[11,36,521];
        Nmax={6,8,5};%
    end

    % 调用局部优化函数
    [SUM2,SC_TEST_PARA2, SC_TEST_H2,SC_TEST_uq2,t_local_timing]=local0914_for2_41(Z,V,Mlabel,SC_TEST_PARA, SC_TEST_H,SUM_TRAIN,SC_TEST_uq,k,Nmax,SUM,BK,E_diff,m_list);
    T_TIMING.phase_total_s(3,:) = T_TIMING.phase_total_s(3,:) + t_local_timing(:,1)';
    T_TIMING.phase_online_s(3,:) = T_TIMING.phase_online_s(3,:) + t_local_timing(:,2)';

   

    %% 更新训练数据并可视化-add41 后
    SUM = SUM2;
    SC_TEST_PARA = SC_TEST_PARA2;
    SC_TEST_H = SC_TEST_H2;

    % 获取最新的训练数据
    SC_SUM_TRAIN = SUM{end,1};
    SC_SUM_TRAINH_H = SUM{end,2};
    SC_TEST_PARA = SUM{end,3};
    SC_TEST_H = SUM{end,4};
    SC_TEST_uq = SUM{end,5};

    % 合并训练数据（修复维度不匹配问题）
    sc_TRAIN_C2 = cell(length(m_list), 1);
    for i = 1:length(m_list)
        if i <= size(SC_SUM_TRAIN, 1) && ~isempty(SC_SUM_TRAIN{i,1}) && ~isempty(SC_SUM_TRAINH_H{i,1})
            sc_TRAIN_C2{i} = [SC_SUM_TRAIN{i,1}, SC_SUM_TRAINH_H{i,1}];
        else
            sc_TRAIN_C2{i} = [];
        end
    end

    % 更新训练数据
    for i = 1:min(length(SUM_TRAIN), length(sc_TRAIN_C2))
        if ~isempty(sc_TRAIN_C2{i})
            if isempty(SUM_TRAIN{i})
                SUM_TRAIN{i} = sc_TRAIN_C2{i};
            else
                SUM_TRAIN{i} = [SUM_TRAIN{i}; sc_TRAIN_C2{i}];
            end
        end
    end

   


    % 清理和显示信息
    fprintf('处理完成！\n');
    fprintf('区域数量: %d\n', nk);
    fprintf('处理的模型: %s\n', mat2str(Mlabel));
    fprintf('总训练数据点数: %d\n', sum(cellfun(@(x) size(x, 1), SUM_TRAIN)));
%可以合并mad_63
% Iteration-only output: ht_sc_T0806();
% Iteration-only output: title(num2str(k));
% Iteration-only output: hold on;
% Iteration-only output: ht_T_boundary_new();
% Iteration-only output: hold off;
end

%可以合并m