% T 系统：从逐步保存的 TSUM 快照复算 support.pdf 表 S2 的相变化率。
% 前四个比较对应 AMFK 的 k=1:4；最后一项单列后续局部修正。
% 表 S2 的早期快照与 Figure 3 绘图文件的早期预测存在版本差异。
% 不使用 newH_labeliter 缓存，也不从最终 TSUM 的历史行代替早期快照。
here = fileparts(mfilename('fullpath'));
data_dir = here;
if isfolder(fullfile(here, 'Indicator'))
    data_dir = fullfile(here, 'Indicator');
end

source_files = {'TSUM_iter0_0903.mat', ...
                'TSUM_iter1_0903.mat', ...
                'TSUM_iter2_0903.mat', ...
                'TSUM_iter3_0911.mat', ...
                'TSUM_iter4_0911.mat', ...
                'SUM1116.mat'};
iterations = 0:5; % 文件编号5为后续局部修正，不是表S2中的常规第5次迭代。
labels = cell(numel(source_files),1);
for index = 1:numel(source_files)
    source_path = fullfile(data_dir, source_files{index});
    if ~isfile(source_path)
        warning('缺少数据文件：%s；不替换其他版本数据。', source_path);
        continue
    end
    source_data = load(source_path, 'SUM');
    if ~isfield(source_data, 'SUM') || isempty(source_data.SUM)
        error('数据文件 %s 不包含有效 SUM。', source_path);
    end
    labels{index} = label_from_saved_sum(source_data.SUM);
    fprintf('编号 %d：%s，SUM 第 %d 行\n', iterations(index), ...
        source_files{index}, size(source_data.SUM,1));
    clear source_data
end

n_compare = numel(iterations)-1;
change_rate = nan(n_compare,1);
changed_points = nan(n_compare,1);
total_points = nan(n_compare,1);
status = repmat("未计算",n_compare,1);
for index = 1:n_compare
    k1 = iterations(index);
    k2 = iterations(index+1);
    if k2 == 5
        fprintf('\n第4步 -> 后续局部修正（文件编号5，不属于表S2的AMFK迭代列）\n');
    else
        fprintf('\n第 %d -> %d 步（表S2：k=%d）\n',k1,k2,k2);
    end
    fprintf('来源：%s -> %s\n',source_files{index},source_files{index+1});
    H_label2 = labels{index};
    H_label3 = labels{index+1};
    if isempty(H_label2) || isempty(H_label3)
        status(index) = "缺少数据";
        continue
    end
    if ~isequal(size(H_label2),size(H_label3))
        error('标签矩阵大小不一致：%s 和 %s。',source_files{index},source_files{index+1});
    end
    diff_mask = H_label2 ~= H_label3;
    diff_count = nnz(diff_mask);
    total_count = numel(H_label2); % 保持原程序的矩形网格分母1403。
    diff_ratio = diff_count / total_count;
    changed_points(index) = diff_count;
    total_points(index) = total_count;
    change_rate(index) = diff_ratio;
    status(index) = "已计算";
    fprintf('Different elements: %d\n',diff_count);
    fprintf('Total elements: %d\n',total_count);
    fprintf('Different ratio: %.6f\n',diff_ratio);
    fprintf('Different percent: %.2f%%\n',diff_ratio*100);
end
results = table(iterations(1:end-1)',iterations(2:end)', ...
    changed_points,total_points,change_rate,status, ...
    'VariableNames',{'FromIteration','ToIteration','ChangedPoints','TotalPoints','ChangeRate','Status'});
disp(results);

function H_label = label_from_saved_sum(history)
% 与原 ht_T_label_energy0924.m 相同：在0.01网格上取严格最低自由能。
alltest_chi = round(0.24:0.01:0.46,4);
alltest_f = round(0.1:0.01:0.7,4);
H_label = zeros(numel(alltest_f),numel(alltest_chi));
H_energy = 100*ones(size(H_label));
m_list = [4,11,36,52,63,88,521,4110,41];
parameters = history{end,3};
energies = history{end,4};
for phase = 1:numel(m_list)
    points = round(parameters{phase},4);
    values = energies{phase};
    assert(size(points,1)==numel(values),'参数点与自由能数量不一致。');
    [in_chi,chi_index] = ismember(points(:,1),alltest_chi);
    [in_f,f_index] = ismember(points(:,2),alltest_f);
    selected = find(in_chi & in_f);
    for point_index = selected(:)'
        row = f_index(point_index);
        col = chi_index(point_index);
        if values(point_index) < H_energy(row,col)
            H_energy(row,col) = values(point_index);
            H_label(row,col) = m_list(phase);
        end
    end
end
end
