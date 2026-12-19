function x_lf = select_lf_points(x_train, x_test, uq_test, num_extra, method)
% x_train: n×d 高保真点
% x_test: m×d 候选点（低保真域）
% uq_test: m×1 不确定性（策略2用到）
% num_extra: 除了 x_train 还需要额外选多少个低保真点
% method: 'uq' 或 'maximin'

% Step 1: 确保 x_train 在 x_test 中
x_test=[x_test;0.27,0.30];%只在最后一步加上
[is_in, loc] = ismember(round(x_train,6), round(x_test,6), 'rows');
assert(all(is_in), 'Error: 所有高保真点必须包含在候选低保真点集中 x_test');

% Step 2: 初始化低保真点集，确保包含高保真点
x_lf = x_test(loc,:);

% Step 3: 剩下的点集（去掉已包含的 x_train）
x_rest = x_test;
x_rest(loc,:) = [];

% Step 4: 选择额外点
if strcmp(method, 'uq')
    % 筛选 uq_test 中对应的剩余部分
    uq_rest = uq_test;
    uq_rest(loc,:) = [];
    x_extra = select_lf_points_uq(x_lf, x_rest, uq_rest, num_extra);
elseif strcmp(method, 'maximin')
    x_extra = select_lf_points_maximin(x_lf, x_rest, num_extra);
else
    error('method must be ''uq'' or ''maximin''');
end

% Step 5: 合并输出
x_lf = [x_lf; x_extra];

end




