function [SUM, SUM_TRAIN, phase_timing] = sym_local0603_3(Z, V, Mlabel, SUM_TRAIN, nk, SNmax, SUM, BK, E_diff)


SC_TEST_PARA=SUM{end,3};
SC_TEST_H=SUM{end,4};
SC_TEST_uq=SUM{end,5};


phase_timing = zeros(5, 2); % Rows: phase IDs; columns: total and online seconds.
mkj = 1;
SC_SUM_TRAIN = cell(5, 1);
SC_SUM_TRAIN_H = cell(5, 1);

for m = Mlabel
    phase_clock = tic;
    Nmax = SNmax{mkj}; mkj = mkj + 1;

    % 载入数据
   %sa_data = ['SUM_DATA_' num2str(m) '.mat'];
  
   %0126
   % if m==5
   %     sa_data = ['SUM_DATA_5_1' '.mat'];
   % else
   %     sa_data = ['SUM_DATA_' num2str(m) '.mat'];
   % end
   sa_data = ['newSUM_DATA_' num2str(m) '.mat'];
   sumdata = load(sa_data); sumdata = sumdata.Data;

    % 提取并去重训练集
    Train = SUM_TRAIN{m};
    Train = Train(Train(:,4) == m, :);
    Train = unique(Train, "rows");

    % 提取特征和标签
    train_para = Train(:,1:2);
    train_H = Train(:,3);
    test_para = SC_TEST_PARA{m};
    test_H = SC_TEST_H{m};
    test_uq = SC_TEST_uq{m};

    diff_idx=[];
 %     % 局部更新
   % [sub_train_para, sub_train_H, sub_test_para, stest_H, stest_uq] = ...
   %     local_select0523(sumdata, train_para, train_H, test_para, test_uq, Z, V, Nmax, BK, E_diff);
% 

 %  %局部更新，对范围有一个收缩
    [sub_train_para, sub_train_H, sub_test_para, stest_H, stest_uq,diff_idx,prediction_seconds] = ...
        local_select0622(m,sumdata, train_para, train_H, test_para, test_uq, Z, V, Nmax, BK, E_diff);
% % 
% 
%     % 更新训练集
    new_Train = [sub_train_para, sub_train_H, m * ones(length(sub_train_H),1)];
    SUM_TRAIN{m} = [SUM_TRAIN{m}; new_Train];

    % 对齐并更新测试集
    if ~isempty(diff_idx)
    test_para(diff_idx,:)=[];
    test_H(diff_idx,:)=[];
    test_uq(diff_idx,:)=[];
    end
    test_para = round(test_para, 4);
    sub_test_para = round(sub_test_para, 4);
%     sub_test_paraR(:,1)=sub_test_para(:,1);sub_test_paraR(:,2)=1-sub_test_para(:,2);
%     sub_test_para=[sub_test_para;sub_test_paraR]; clear sub_test_paraR
%     stest_H=[stest_H;stest_H];stest_uq=[stest_uq;stest_uq];
    [~, id1, id2] = intersect(test_para, sub_test_para, 'rows');

    if ~isempty(stest_H)
        test_H(id1) = stest_H(id2);
        test_uq(id1) = stest_uq(id2);
    else
        test_para(id1,:) = [];
        test_H(id1) = [];
        test_uq(id1) = [];
        sub_test_para = [];
    end

    % 存储每一类的局部训练
    SC_SUM_TRAIN{m} = sub_train_para;
    SC_SUM_TRAIN_H{m} = sub_train_H;

    % 更新测试数据
    SC_TEST_PARA{m} = test_para;
    SC_TEST_H{m} = test_H;
    SC_TEST_uq{m} = test_uq;

    phase_timing(m, :) = [toc(phase_clock), prediction_seconds];
    % title(['sub' num2str(m)])
end

% 聚合所有结果到 SUM
SUM{end+1, 1} = SC_SUM_TRAIN;
SUM{end,   2} = SC_SUM_TRAIN_H;
SUM{end,   3} = SC_TEST_PARA;
SUM{end,   4} = SC_TEST_H;
SUM{end,   5} = SC_TEST_uq;

 SC_SUM_TRAINH_H=SC_SUM_TRAIN_H;
% J=1;
% ht_sc_AB2
% J=3;
% ht_sc_AB2
% J=2;
% ht_sc_AB2
% J=5;
% ht_sc_AB2


% 可视化
% ht_sc_AB0603;

% ht_sc_AB0603;
%ht_sc_AB3
% hold on
% ht_boundary;

% z_level = 10;
% X = [V(2,:), V(2,1)];
% Y = [V(1,:), V(1,1)];
% Zt = z_level * ones(size(X));
% plot3(X, Y, Zt, 'r-', 'LineWidth', 2);

% z_height = 12;
% fill3([Z(3), Z(4), Z(4), Z(3)], ...
%       [Z(1), Z(1), Z(2), Z(2)], ...
%       z_height * ones(1,4), ...
%       'k', ...
%       'FaceColor', 'none', ...
%       'EdgeColor', 'k', ...
%       'LineWidth', 1.5);

% title(num2str(nk))
% hold off

end
