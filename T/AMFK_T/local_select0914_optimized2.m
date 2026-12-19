function [noexist_points, new_train_points, new_train_values, selected_test_points, predicted_test_values, predicted_uncertainty, diff_indices,below_threshold, above_threshold,prediction_seconds] = ...
    local_select0914_optimized2(model_id, complete_data, training_points, training_values, ...
                              test_points, test_uncertainty, region_bounds, region_vertices, ...%z,v
                              max_points, background_set, energy_differences,oriBK)
% 鍦ㄦ寚瀹氬尯鍩熷唴閫夋嫨璁粌鐐瑰拰娴嬭瘯鐐癸紝骞惰繘琛孠riging棰勬祴
%
% 杈撳叆:
%   model_id - 妯″瀷鏍囪瘑绗?
%   complete_data - 瀹屾暣鏁版嵁闆?
%   training_points - 璁粌鐐瑰潗鏍?
%   training_values - 璁粌鐐瑰搴斿?
%   test_points - 娴嬭瘯鐐瑰潗鏍?
%   test_uncertainty - 娴嬭瘯鐐逛笉纭畾鎬?
%   region_bounds - 鍖哄煙杈圭晫 [x_min, x_max, y_min, y_max]
%   region_vertices - 鍖哄煙椤剁偣
%   max_points - 鏈澶ч夋嫨鐐规暟
%   background_set - 鑳屾櫙鐐归泦
%   energy_differences - 鑳介噺宸紓鏁版嵁
%   oriBK-涓庤兘閲忓煎尮閰嶇殑鍙傛暟鐐?
%
% 杈撳嚭:
%   new_train_points - 鏂板璁粌鐐?
%   new_train_values - 鏂板璁粌鐐瑰?
%   selected_test_points - 閫夋嫨鐨勬祴璇曠偣
%   predicted_test_values - 棰勬祴鐨勬祴璇曠偣鍊?
%   predicted_uncertainty - 棰勬祴鐨勪笉纭畾鎬?
%   diff_indices - 宸紓鐐圭储寮?

% 鍒濆鍖栬緭鍑?
new_train_points = [];
new_train_values = [];
prediction_seconds = 0; % No update means no online prediction time.

% 鏁版嵁棰勫鐞嗭細鍥涜垗浜斿叆鎻愰珮鍖归厤绮惧害
%1025,绮惧害鎻愬崌4鍒?
complete_data = round(complete_data(complete_data(:,4) ~= 0, :), 4);
training_points = round(training_points, 4);
test_points = round(test_points, 4);
background_points = round(background_set, 4);



% --- Step 1: 绛涢夊尯鍩熷唴鐨勭偣 ---
% 绛涢夊尯鍩熷唴鐨勮缁冪偣
in_region_train_mask = training_points(:,1) >= region_bounds(1) & ...
                       training_points(:,1) <= region_bounds(2) & ...
                       training_points(:,2) >= region_bounds(3) & ...
                       training_points(:,2) <= region_bounds(4);
region_train_points = training_points(in_region_train_mask, 1:2);
region_train_values = training_values(in_region_train_mask);

% 绛涢夊尯鍩熷唴鐨勮儗鏅偣
in_region_bg_mask = background_points(:,1) >= region_bounds(1) & ...
                    background_points(:,1) <= region_bounds(2) & ...
                    background_points(:,2) >= region_bounds(3) & ...
                    background_points(:,2) <= region_bounds(4);
region_bg_points = background_points(in_region_bg_mask, 1:2);
%--------------------------------------------------------------------------
[~, in_region_energy_diff] = ismember(region_bg_points, oriBK, 'rows');
region_energy_diff = energy_differences(in_region_energy_diff);
%--------------------------------------------------------------------------
%09.21涓婃湁鏁堜笅鏃犳晥锛屽洜涓哄尯鍩熺缉鍑忥紝浣嗚兘閲忓樊骞舵湭缂╁噺锛屾墍浠ヤ笅鏍囦笉瀵?
%region_energy_diff = energy_differences(in_region_bg_mask);

% --- Step 2: 鍦ㄥ瓙鍖哄煙鍐呴夋嫨琛ュ厖鏍锋湰 ---
%test_para, test_uq, new_para, new_H, updated_para, updated_H,noexist_points,below_threshold, above_threshold
[updated_test_points, updated_test_uncertainty, new_points, new_values,noexist_points, ~,~,below_threshold, above_threshold] = ...
    local_select_add0914_optimized(model_id, complete_data, region_train_points, ...
                                  region_train_values, region_bg_points, ...
                                  region_energy_diff, test_points, test_uncertainty, ...
                                  region_vertices, max_points, background_set);

% 鎵惧嚭宸紓鐐?
[~, diff_indices] = setdiff(test_points, updated_test_points, 'rows');

% 鏇存柊娴嬭瘯鏁版嵁
test_points = updated_test_points;
test_uncertainty = updated_test_uncertainty;

% 鍚堝苟璁粌鏁版嵁
region_train_points = [region_train_points; new_points];
region_train_values = [region_train_values; new_values];

% 绛涢夊尯鍩熷唴鐨勬祴璇曠偣
in_region_test_mask = test_points(:,1) >= region_bounds(1) & ...
                     test_points(:,1) <= region_bounds(2) & ...
                     test_points(:,2) >= region_bounds(3) & ...
                     test_points(:,2) <= region_bounds(4);
selected_test_points = test_points(in_region_test_mask, :);
% % %鍙敼鎰熷叴瓒ｇ殑test-0930(娌℃垚鍔?
 % 姝ラ1: 绛涢夊尯鍩熷唴鐨勮儗鏅偣
   
       % in_region_test_mask = points_in_parallelogram2(test_points, region_vertices);
       % selected_test_points =  test_points(in_region_test_mask, 1:2);
    


% 瀛樺偍鏂板璁粌鐐?
new_train_points = [new_train_points; new_points];
new_train_values = [new_train_values; new_values];

% --- Step 3: Kriging棰勬祴 ---
if ~isempty(new_train_points)
    % 鍑嗗涓嶇‘瀹氭ф暟鎹?
    [~, test_indices] = ismember(selected_test_points, test_points, 'rows');
    test_uncertainty_subset = test_uncertainty(test_indices, :);

  %1026淇敼-浠呴拡瀵?鎴?1
  if ismember(model_id, [4, 41])
      % mask = (region_train_points(:,1) == 0.35) & (region_train_points(:,2) == 0.4);
      % region_train_points(mask, :) = [];

      m = model_id;
% Legacy workstation-specific path omitted from the release copy.
      loaded_data = load(fullfile(fileparts(fileparts(mfilename('fullpath'))),'Data',['Data' num2str(m) '_5.mat']));
      datam = loaded_data.(['data', num2str(m)]);  % 鍔ㄦ佽幏鍙栧彉閲忓悕
      [~, idx] = ismember(region_train_points(:,1:2), datam(:,1:2), 'rows');
      region_train_values=datam(idx,3);
  end
    
    % 鎵цKriging棰勬祴
    [predicted_test_values, prediction_std, ~, prediction_seconds] = MF_Kriging_uq2(...
        region_train_points, region_train_values, selected_test_points, ...
        test_uncertainty_subset, region_bounds);
    predicted_uncertainty = prediction_std;
    
    %灞閮ㄧ殑杩戜技鍜屾洿鏂?
    % % 鍙鍖栭娴嬬粨鏋?
    %12-25鎶婄敾鍥剧殑绋嬪簭娉ㄩ噴鎺?
    % visualize_prediction_results(selected_test_points, predicted_test_values, ...
    %                            region_train_points, region_train_values);
else
    predicted_test_values = [];
    predicted_uncertainty = [];
end

end

%% 杈呭姪鍑芥暟
function visualize_prediction_results(test_points, test_values, train_points, train_values)
% 鍙鍖栭娴嬬粨鏋?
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