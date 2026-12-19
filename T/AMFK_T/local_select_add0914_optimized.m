function [test_para, test_uq, new_para, new_H,noexist_points,updated_para, updated_H,below_threshold, above_threshold] = ...
    local_select_add0914_optimized(model_id, sumdata, train_para, train_H, ...
                                  sub_BK_para, sub_E_diff, test_para, test_uq, ...
                                  region_vertices, max_points, full_background)
% 从不确定性高且靠近偏好点的区域选取代表性采样点
% 输入参数使用有意义的名称，减少重复命名
%updated_para 是子区域内所有的存在点
%noexist_points是子区域内所有的不存在点
    % 初始化输出
    new_para = [];
    new_H = [];
    
    % 步骤1: 筛选区域内的背景点
    if ~isempty(sub_BK_para)
        in_bg_idx = points_in_parallelogram(sub_BK_para', region_vertices);
        region_bg_para = sub_BK_para(in_bg_idx, 1:2);
    else
        region_bg_para = zeros(0, 2);
        in_bg_idx = [];
    end

    % 步骤2: 筛选区域内的训练点
    if ~isempty(train_para)
        in_train_idx = points_in_parallelogram(train_para', region_vertices);
        existing_train_points = train_para(in_train_idx, 1:2);
    else
        existing_train_points = zeros(0, 2);
        in_train_idx = [];
    end

    % 步骤3: 获取库中未选到已知训练点
    [is_in_train, ~] = ismember(sumdata(:,1:2), existing_train_points, 'rows');
    unique_data = sumdata(~is_in_train, :);
    
    if ~isempty(unique_data)
        in_unique_idx = points_in_parallelogram(unique_data(:,1:2)', region_vertices);
        unique_data = unique_data(in_unique_idx, :);
    else
        error('库中无可选的训练点');
    end

    % 步骤4: 获取候选点（不在训练集中的背景点）
    if ~isempty(region_bg_para)
        [is_in_training, ~] = ismember(region_bg_para, existing_train_points, 'rows');
        valid_indices = ~is_in_training;
        candidate_points = round(region_bg_para(valid_indices, :), 7);
        candidate_energy_diff = sub_E_diff(valid_indices);
    else
        candidate_points = zeros(0, 2);
        candidate_energy_diff = [];
        error('背景点无可选的训练点');
    end

    % 步骤5: 匹配测试点和候选点（确定候选点的不确定性指标）
    [is_matched, match_indices] = ismember(test_para, candidate_points, 'rows');
    intersection_idx = find(is_matched);
    valid_match_idx = match_indices(intersection_idx);
    
    matched_points = candidate_points(valid_match_idx, :);
    matched_energy_diff = candidate_energy_diff(valid_match_idx);
    matched_uncertainty = test_uq(intersection_idx);

    % 步骤6: 计算权重并选择点
    if ~isempty(matched_points)
        % 归一化权重
        weight_uncertainty = normalize(matched_uncertainty, 'range');
        weight_energy = normalize(matched_energy_diff, 'range');
        
        % 计算距离权重
        if isempty(existing_train_points)
            weight_distance = zeros(length(matched_points),1);
        else
        distances = pdist2(matched_points, existing_train_points);
        min_distances = min(distances, [], 2);
        weight_distance = normalize(min_distances, 'range');
        end

        % 设置权重系数
        %weight_coeff = [1, 2, 4];
        %weight_coeff = [1, 2, 1];
        weight_coeff = [1, 1, 2];
        
        total_weight = sum(weight_coeff);
        norm_coeff = weight_coeff / total_weight;
        
        % 计算综合权重
        combined_weight = norm_coeff(1) * weight_uncertainty + ...
                         norm_coeff(2) * weight_energy + ...
                         norm_coeff(3) * weight_distance;
        
        % 选择点
        selected_points = [];
        current_train_set = existing_train_points;
        current_candidates = matched_points;
        current_uncertainty = weight_uncertainty;
        current_energy = weight_energy;
        current_combined_weight = combined_weight;
        
        for select_idx = 1:max_points
            if isempty(current_candidates)
                error('可用候选点数少于最大选择数，提前终止采样。');
            end
            
            [~, max_idx] = max(current_combined_weight);
            selected_point = current_candidates(max_idx, :);
            selected_points = [selected_points; selected_point];
            current_train_set = [current_train_set; selected_point];
            
            % 移除已选点
            current_candidates(max_idx, :) = [];
            current_uncertainty(max_idx) = [];
            current_energy(max_idx) = [];
            current_combined_weight(max_idx) = [];
            
            % 重新计算距离权重
            if ~isempty(current_candidates)
                new_distances = pdist2(current_candidates, current_train_set);
                new_min_distances = min(new_distances, [], 2);
                new_distance_weight = normalize(new_min_distances, 'range');
                
                current_combined_weight = norm_coeff(1) * current_uncertainty + ...
                                         norm_coeff(2) * current_energy + ...
                                         norm_coeff(3) * new_distance_weight;
            end
        end
    else
        selected_points = [];
    end
    
    %为了看选出哪些测试点---------------------------------------------------------------------
    %[36,11,521,4]:5,2,6.4

    
    fn = size(selected_points,1);
    % %if fn>1
    % figure
    % plot(selected_points(:,2), selected_points(:,1), ...
    %     'r^', 'MarkerSize', 12);
    % hold on
    % 
    % % 向量化标注：把每个点的编号转成字符串数组
    % labels = arrayfun(@num2str, 1:fn, 'UniformOutput', false);
    % 
    % % 一次性在所有点上加标签
    % text(selected_points(1:fn,2), selected_points(1:fn,1), labels, ...
    %     'HorizontalAlignment','center', 'VerticalAlignment','middle', ...
    %     'FontSize',12, 'Color','k', 'FontWeight','bold');
    % hold on
    % ht_T_boundary
    % hold off
    % %end
    %-----------------------------------------------------------------------------

    % 步骤7: 分类选中的点，分为状态存在和不存在
    if ~isempty(selected_points)
        [is_in_data, data_indices] = ismember(selected_points, unique_data(:,1:2), 'rows');
        %观察取样点
        selected_points
        is_in_data
        noexist_points = selected_points(~is_in_data, :);%不存在点
        new_point_indices = data_indices(is_in_data & data_indices > 0);
        new_points = unique_data(new_point_indices, 1:2);%存在点
    else
        noexist_points = [];
        new_points = [];
    end

%     % 步骤8: 更新测试数据，根据状态不存在的点把测试点的区域逐步缩小 (选点区域的点没确定完先不要实现)
%     if ~isempty(known_points)
%        [test_para, test_uq] = clean_and_interpolate(test_para, test_uq, known_points);
%     end

    % 步骤8: 更新测试数据，根据状态不存在的点把测试点的区域逐步缩小 (选点区域的点没确定完先不要实现)
    below_threshold=[];
     above_threshold=[];
     % 第二次迭代未加边界缩小1003，将错了
    % %第二次迭代后不添加
    % % % %if model_id~=52
    % if ~isempty(noexist_points)%不存在点
    %     if ~isempty(new_points)%新增存在点
    %         [below_threshold, above_threshold] = clean_testpoint(test_para, test_uq, round(noexist_points,4),[new_points;existing_train_points]);
    %     end
    % end
      %end
    % 步骤9: 获取新增点的数据
    if ~isempty(new_points)
        [is_found, found_indices] = ismember(new_points, unique_data(:,1:2), 'rows');
        valid_indices = found_indices(is_found);
        new_para = unique_data(valid_indices, 1:2);
        new_H = unique_data(valid_indices, 3);
        %new=[new_para,new_H]
    else
        new_para = zeros(0, 2);
        new_H = zeros(0, 1);
    end

    % 步骤10: 构建更新后的训练集
    updated_para = [train_para; new_para];
    updated_H = [train_H; new_H];

    % 步骤11: 可视化新增点
    % if ~isempty(new_para)
    %     figure;
    %     plot(new_para(:,2), new_para(:,1), 'r*', 'MarkerSize', 8, 'LineWidth', 1.5);
    %     axis([0.1, 0.9, 0.1, 0.4]);
    %     hold on;
    %     ht_T_boundary();
    %     %xlabel('参数 f');
    %     xlabel('参数 f','Interpreter','none');
    %     ylabel('参数 chi','Interpreter','none');
    %     title([num2str(model_id) '新增采样点分布'],'Interpreter','none');
    % 
    %     grid on;
    %     hold off;
    % end
end