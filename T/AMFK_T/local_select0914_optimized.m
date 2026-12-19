function [noexist_points, new_train_points, new_train_values, selected_test_points, predicted_test_values, predicted_uncertainty, diff_indices,below_threshold, above_threshold,prediction_seconds] = ...
    local_select0914_optimized(model_id, complete_data, training_points, training_values, ...
                              test_points, test_uncertainty, region_bounds, region_vertices, ...%z,v
                              max_points, background_set, energy_differences,oriBK)
% 在指定区域内选择训练点和测试点，并进行Kriging预测
%
% 输入:
%   model_id - 模型标识
%   complete_data - 完整数据
%   training_points - 训练点坐
%   training_values - 训练点对应
%   test_points - 测试点坐
%   test_uncertainty - 测试点不确定
%   region_bounds - 区域边界 [x_min, x_max, y_min, y_max]
%   region_vertices - 区域顶点
%   max_points - 朢大择点数
%   background_set - 背景点集
%   energy_differences - 能量差异数据
%   oriBK-与能量匹配的参数
%
% 输出:
%   new_train_points - 新增训练
%   new_train_values - 新增训练点
%   selected_test_points - 选择的测试点
%   predicted_test_values - 预测的测试点
%   predicted_uncertainty - 预测的不确定
%   diff_indices - 差异点索

% 初始化输
new_train_points = [];
new_train_values = [];
prediction_seconds = 0; % No update means no online prediction time.

% 数据预处理：四舍五入提高匹配精度
%1025,精度提升4
complete_data = round(complete_data(complete_data(:,4) ~= 0, :), 4);
training_points = round(training_points, 4);
test_points = round(test_points, 4);
background_points = round(background_set, 4);



% --- Step 1: 筛区域内的点 ---
% 筛区域内的训练点
in_region_train_mask = training_points(:,1) >= region_bounds(1) & ...
                       training_points(:,1) <= region_bounds(2) & ...
                       training_points(:,2) >= region_bounds(3) & ...
                       training_points(:,2) <= region_bounds(4);
region_train_points = training_points(in_region_train_mask, 1:2);
region_train_values = training_values(in_region_train_mask);

% 筛区域内的背景点
in_region_bg_mask = background_points(:,1) >= region_bounds(1) & ...
                    background_points(:,1) <= region_bounds(2) & ...
                    background_points(:,2) >= region_bounds(3) & ...
                    background_points(:,2) <= region_bounds(4);
region_bg_points = background_points(in_region_bg_mask, 1:2);
%--------------------------------------------------------------------------
[~, in_region_energy_diff] = ismember(region_bg_points, oriBK, 'rows');
region_energy_diff = energy_differences(in_region_energy_diff);
%--------------------------------------------------------------------------
%09.21上有效下无效，因为区域缩减，但能量差并未缩减，所以下标不
%region_energy_diff = energy_differences(in_region_bg_mask);

% --- Step 2: 在子区域内择补充样本 ---
%test_para, test_uq, new_para, new_H, updated_para, updated_H,noexist_points,below_threshold, above_threshold
[updated_test_points, updated_test_uncertainty, new_points, new_values,noexist_points, ~,~,below_threshold, above_threshold] = ...
    local_select_add0914_optimized(model_id, complete_data, region_train_points, ...
                                  region_train_values, region_bg_points, ...
                                  region_energy_diff, test_points, test_uncertainty, ...
                                  region_vertices, max_points, background_set);

% 找出差异
[~, diff_indices] = setdiff(test_points, updated_test_points, 'rows');

% 更新测试数据
test_points = updated_test_points;
test_uncertainty = updated_test_uncertainty;

% 合并训练数据
region_train_points = [region_train_points; new_points];
region_train_values = [region_train_values; new_values];

% 筛区域内的测试点
in_region_test_mask = test_points(:,1) >= region_bounds(1) & ...
                     test_points(:,1) <= region_bounds(2) & ...
                     test_points(:,2) >= region_bounds(3) & ...
                     test_points(:,2) <= region_bounds(4);
selected_test_points = test_points(in_region_test_mask, :);
% % %只改感兴趣的test-0930(没成
 % 步骤1: 筛区域内的背景点
   
       % in_region_test_mask = points_in_parallelogram2(test_points, region_vertices);
       % selected_test_points =  test_points(in_region_test_mask, 1:2);
    


% 存储新增训练
new_train_points = [new_train_points; new_points];
new_train_values = [new_train_values; new_values];

% --- Step 3: Kriging预测 ---
if ~isempty(new_train_points)
    % 准备不确定数
    [~, test_indices] = ismember(selected_test_points, test_points, 'rows');
    test_uncertainty_subset = test_uncertainty(test_indices, :);

  %1026修改-仅针1
  if ismember(model_id, [4, 41])
      mask = (region_train_points(:,1) == 0.35) & (region_train_points(:,2) == 0.4);
      region_train_points(mask, :) = [];

      m = model_id;
% Legacy workstation-specific path omitted from the release copy.
      loaded_data = load(fullfile(fileparts(fileparts(mfilename('fullpath'))),'Data',['Data' num2str(m) '_5.mat']));
      datam = loaded_data.(['data', num2str(m)]);  % 动获取变量名
      [~, idx] = ismember(region_train_points(:,1:2), datam(:,1:2), 'rows');
      region_train_values=datam(idx,3);
  end
    
    % 执行Kriging预测
    [predicted_test_values, prediction_std, ~, prediction_seconds] = MF_Kriging_uq2(...
        region_train_points, region_train_values, selected_test_points, ...
        test_uncertainty_subset, region_bounds);
    predicted_uncertainty = prediction_std;
    
    %屢部的近似和更
    % % 可视化预测结
    %12-25把画图的程序注释
    % visualize_prediction_results(selected_test_points, predicted_test_values, ...
    %                            region_train_points, region_train_values);
else
    predicted_test_values = [];
    predicted_uncertainty = [];
end

end

%% 辅助函数
function visualize_prediction_results(test_points, test_values, train_points, train_values)
% 可视化预测结
%{
% CODEx cleanup: helper debug visualization disabled; keep ht_sc/ht_T_boundary plots only.
    figure;
    plot3(test_points(:,2), test_points(:,1), test_values, 'r.', 'MarkerSize', 12);
    hold on;
    plot3(train_points(:,2), train_points(:,1), train_values, 'b^', 'MarkerSize', 8, 'LineWidth', 1.5);
    xlabel('Y Coordinate');
    ylabel('X Coordinate');
    zlabel('Predicted Value');
    title('Kriging Prediction Results');
    legend('Test Points', 'Training Points');
    grid on;
    hold off;
%}
end