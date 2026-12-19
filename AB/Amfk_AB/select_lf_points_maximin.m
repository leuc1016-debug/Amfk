function x_extra = select_lf_points_maximin(x_train, x_rest, num_extra)
x_extra = [];
for i = 1:num_extra
    D = pdist2(x_rest, [x_train; x_extra]);
    min_dist = min(D,[],2);
    [~, idx] = max(min_dist);
    x_extra = [x_extra; x_rest(idx,:)];
    x_rest(idx,:) = [];
end
end
