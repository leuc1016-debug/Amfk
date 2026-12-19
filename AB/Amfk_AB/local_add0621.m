function [test_para,test_uq,new_para, new_H, updated_para, updated_H] = local_add0621(m,sumdata, train_para,train_H,sub_BK_para, sub_E_diff,test_para, test_uq,V, Nmax,BK)
% 优先从不确定性高且靠近偏好点的区域，选取代表性采样点
% ---------- 背景集中区域 V 内的点 ----------
if ~isempty(sub_BK_para)
    in_BK_idx = points_in_parallelogram(sub_BK_para', V);
    zsub_BK_para = sub_BK_para(in_BK_idx, 1:2);
    %zsub_E_diff=sub_E_diff(in_BK_idx);
else
    zsub_BK_para = zeros(0, 2);
    in_BK_idx = [];
end

%需要已知的训练点——补充train_para的输入
%---------- 训练集中区域 V 内的点 ----------
if ~isempty(train_para)
    in_train_idx = points_in_parallelogram(train_para', V);
    B = train_para(in_train_idx, 1:2);
else
    B = zeros(0, 2);
    in_train_idx = [];
end

[found, idx] = ismember(sumdata(:,1:2), B, 'rows');
sumdata_only = sumdata(~found, :);
if ~isempty(sumdata_only)
    in_sumdata_only_idx = points_in_parallelogram(sumdata_only(:,1:2)', V);
    sumdata_only = sumdata_only(in_sumdata_only_idx,:);
else
     error('无可选的训练点');
end
% ---------- 过滤出未在训练集中的点 ----------
[is_new, ~] = ismember(zsub_BK_para, B, 'rows');
valid_idx = in_BK_idx(~is_new);
candidate_pts = round(sub_BK_para(valid_idx, :), 4);
zsub_E_diff=sub_E_diff(valid_idx);


% ---------- 匹配不确定性指标 ----------
[found, idx] = ismember(test_para, candidate_pts, 'rows');
intersection_idx = find(found);
matched_idx = idx(intersection_idx);
%区域可能提前限制比如4限制在0.4所以需要再次选取
candidate_pts = candidate_pts(matched_idx, :);
zsub_E_diff=zsub_E_diff(matched_idx);
% ========== 第一阶段：对每个候选点算权重 ==========
%权重1：不确定性
%selected_uq = test_uq(matched_idx);
w1= test_uq(matched_idx);
w1=normalize(w1, 'range');
%权重2：能量接近的地方
%提前选好，只要找到BK_para对应的下标就好
w2= zsub_E_diff;
w2=normalize(w2, 'range');
%权重3：每个候选点对应位置
D = pdist2(candidate_pts(:,1:2), B);
%score = min(D, [], 2);
w3 = min(D, [], 2);
w3=normalize(w3, 'range');
%W=w1+w2+w3;
a1=1;a2=2;a3=4;
%a1=1;a2=2;a3=1;%0721
a=sum([a1,a2,a3]);
a1=a1/a;a2=a2/a;a3=a3/a;
%a1=1;a2=2;a3=1;
W = 0;
if any(w1) W = W +a1*w1; end
if any(w2) W = W + a2*w2; end
if any(w3) W = W +a3* w3; end
final_pts=[];
for i = 1:Nmax
    if isempty(candidate_pts)
        error('可用候选点数少于 Nmax，提前终止采样。');
    end

    [~, idx_w] = max(W);
    candidate_pts(idx_w,1:2);
    final_pts=[final_pts;candidate_pts(idx_w,1:2)]; B=[B; candidate_pts(idx_w,1:2)];
    w1(idx_w)=[];w2(idx_w)=[];candidate_pts(idx_w,:)=[];
    D = pdist2(candidate_pts(:,1:2), B);w3 = min(D, [], 2);w3=normalize(w3, 'range');
    W = 0;
    if any(w1) W = W +a1*w1; end
    if any(w2) W = W + a2* w2; end
    if any(w3) W = W + a3*w3; end
end

[~, idx] = ismember(final_pts, sumdata_only(:,1:2), 'rows');

existing_pts = final_pts(idx ~= 0, :);
known_pts = final_pts(idx == 0, :);

allpoint=final_pts
idx
unexist=known_pts
%存在点之外260124
% if ismember(m,[1,2,5])
% if ~isempty(known_pts)
% [test_para, test_uq] = clean_and_interpolate(test_para, test_uq, known_pts);
% end
% end
% %存在点之内，状态3
% if m==3
%     if ~isempty(known_pts)
%         [test_para, test_uq] = clean_and_interpolate3(test_para, test_uq, known_pts);
%     end
% %     figure
% %     plot(test_para(:,2),test_para(:,1),'b.')
% end






% %需要真实的final_pts
% final_pts
 %[~, idx] = ismember(final_pts, sumdata_only(:,1:2), 'rows');
 [~, idx] = ismember(existing_pts, sumdata_only(:,1:2), 'rows');
% %idx=0的点即不存在，对测试集进行缩减.
% id=idx(find(idx==0));known_pts=final_pts(id,:);
% 
% [test_para, test_uq] = clean_and_interpolate(test_para,test_uq, known_pts);
% 
% no_id=idx(find(idx~=0));
% %匈牙利算法（Hungarian algorithm）进行 最优匹配 使得总距离之和最小（全局最优分配）
% cost = pdist2(final_pts, sumdata_only(no_id,1:2));
% [assignment, ~] = matchpairs(cost, 1e10);
% ========== 确定新增点的索引 ==========

%selected_flag = assignment(:,2);
selected_flag = idx;

% ========== 构建训练集 ==========
new_para = sumdata_only(selected_flag, 1:2);
% figure
% plot(new_para(:,2),new_para(:,1),'r*')
% axis([0.1,0.9,0.1,0.4])

% hold on
% ht_boundary

new_H    = sumdata_only(selected_flag, 3);
updated_para = [train_para(in_train_idx,:); new_para];
updated_H    = [train_H(in_train_idx,:);    new_H];
end
