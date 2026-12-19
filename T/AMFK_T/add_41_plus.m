for i = 9
    t_phase_clock = tic;
    m =41 ;
    AL=0.26; AR=0.49;
   % AL=0.3; AR=0.4;
    % 加载训练数据
    %0728调整41顺序后的修改
     filename = fullfile(fileparts(fileparts(mfilename('fullpath'))),'Data','sparse_grid',['sparse_grid' num2str(m) '_3.mat']);
    %filename = ['./Data/sparse_grid/sparse_grid' num2str(m) '_2.mat'];
    data = load(filename, 'Aim_data');
    A_trainall = data.Aim_data;

    A_trainall([2;3],:)=[];
    % 去除重复行
    [~, ia] = unique(A_trainall(:, 1:2), 'rows', 'stable');
    A_trainall = A_trainall(ia, :);
% Legacy workstation-specific path omitted from the release copy.
    % data = load(filename).data41;
    % filtered_data = data(data(:,4) ~= 0, :);  % 过滤第4列非零的行
    % 
    % % 随机选择两行
    % if size(filtered_data, 1) >= 2
    %     selected_rows = filtered_data(randperm(size(filtered_data, 1), 2), :);
    %     disp(selected_rows);
    % end
    % A_trainall = [A_trainall;
    %    selected_rows];
     A_trainall = [A_trainall;
        0.360000000000000	0.340000000000000	-0.471629000000000	41
        0.440000000000000	0.340000000000000	-2.03715900000000	41];

    % 训练数据
    train = A_trainall;

    %     figure
    %     plot(train(:,2),train(:,1),'r^')
    %     hold on;
    %     ht_T_boundary();
    %     hold off;

    % 测试数据处理
    test_para = Alltest_para(Alltest_para(:,2) >= AL & Alltest_para(:,2) <= AR, :);

    % gPC分析
    train_para = train(:, 1:2);
    train_H = train(:, 3);
    model_region_bounds = [xa, xb, AL, AR];
    [test_H, Y_std, ~, t_prediction_s] = gPC_le_uq(train_para, train_H, model_region_bounds, test_para);

    % 存储结果
    SC_SUM_TRAIN{i,1} = train_para;
    SC_SUM_TRAINH_H{i,1} = train_H;
    SC_TEST_PARA{i,1} = test_para;
    SC_TEST_H{i,1} = test_H;
    SC_TEST_uq{i,1} = Y_std * ones(length(test_H), 1);
    SUM_TRAIN{i,1} = train(:, 1:3);
    T_TIMING.phase_total_s(1,i) = toc(t_phase_clock);
    T_TIMING.phase_online_s(1,i) = t_prediction_s;
end
%SUM{end,:} = {SC_SUM_TRAIN, SC_SUM_TRAINH_H, SC_TEST_PARA, SC_TEST_H, SC_TEST_uq};
Noexist=cell(9,1);
temp = {SC_SUM_TRAIN, SC_SUM_TRAINH_H, SC_TEST_PARA, SC_TEST_H, SC_TEST_uq,Noexist};
SUM(end,:) = temp;

