% 同时计算第 0->1 步和第 1->2 步的相标签变化率。
here = fileparts(mfilename('fullpath'));
change_rate = nan(2,1);
changed_points = zeros(2,1);
previous_nonzero = zeros(2,1);

for k = 0:1
    S1 = load(fullfile(here, sprintf('H_label0409_%d.mat', k)), 'H_label');
    S2 = load(fullfile(here, sprintf('H_label0409_%d.mat', k+1)), 'H_label');
    a1 = S1.H_label;
    a2 = S2.H_label;
    assert(isequal(size(a1), size(a2)), '第 %d 和 %d 步的标签矩阵大小不一致。', k, k+1);

    % 两个标签均为 0 时，自然不会计为变化点。
    diff_mask = (a1 ~= a2);
    num_different = sum(diff_mask(:));
    num_a1_nonzero = sum(a1(:) ~= 0);

    ratio = NaN;
    if num_a1_nonzero > 0
        ratio = num_different / num_a1_nonzero;
    else
        warning('第 %d 步没有非零标签，无法计算该步变化率。', k);
    end

    changed_points(k+1) = num_different;
    previous_nonzero(k+1) = num_a1_nonzero;
    change_rate(k+1) = ratio;

    fprintf('\n第 %d -> %d 步\n', k, k+1);
    fprintf('相同位置不同元素的数量: %d\n', num_different);
    fprintf('a1 中非零元素的数量: %d\n', num_a1_nonzero);
    fprintf('占 a1 非零元素的比例: %.4f%%\n', ratio * 100);
end

% 两行分别对应 0->1、1->2；ChangeRate 保存比例，而非百分数。
results = table((0:1)', (1:2)', changed_points, previous_nonzero, change_rate, ...
    'VariableNames', {'FromIteration','ToIteration','ChangedPoints','PreviousNonzero','ChangeRate'});
