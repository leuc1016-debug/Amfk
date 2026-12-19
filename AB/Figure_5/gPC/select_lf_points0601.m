function x_lf = select_lf_points0601(x_train, x_test, uq_test, num_extra, method)
%AB:chi有0.105，0.109这些，跳出test set 把第一个限制去掉
% x_train: n×d 高保真点
% x_test: m×d 候选点（低保真域）
% uq_test: m×1 不确定性（策略2用到）
% num_extra: 除了 x_train 还需要额外选多少个低保真点
% method: 'uq' 或 'maximin'

% Step 1~2: 初始化低保真点集为 x_train，不强制其包含于 x_test
[is_in, loc] = ismember(round(x_train,6), round(x_test,6), 'rows');
x_lf = x_train;

% Step 3: 构建剩余低保真候选点集（从 x_test 中去掉重合部分）
x_rest = x_test;
x_rest(is_in,:) = [];

% Step 4~5 
if strcmp(method, 'uq')
    uq_rest = uq_test;
    uq_rest(is_in,:) = [];
    x_extra = select_lf_points_uq(x_lf, x_rest, uq_rest, num_extra);
elseif strcmp(method, 'maximin')
    x_extra = select_lf_points_maximin(x_lf, x_rest, num_extra);
else
    error('method must be ''uq'' or ''maximin''');
end

x_lf = [x_lf; x_extra];


end




