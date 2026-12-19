function [new_train_para, new_train_H, sub_test_para, stest_H,stest_uq,diff_idx,prediction_seconds] = ...
   local_select0622(m,sumdata, train_para, train_H, test_para, test_uq, Z, V,  Nmax,BK,E_diff)
% 初始
new_train_para = []; new_train_H    = [];
prediction_seconds = 0; % No model update means no online prediction time.
% 删除 sumdata 中无效项，并四舍五入提高匹配精度
sumdata = round(sumdata(sumdata(:,4)~=0, :), 4);train_para = round(train_para, 4);test_para  = round(test_para, 4);BK_para  = round(BK, 4);
% --- Step 1: 第一阶段区域 Z 内进行筛选背景点和测试点 ---
in_train_idx = find(train_para(:,1) >= Z(1) & train_para(:,1) <= Z(2) & ...
                    train_para(:,2) >= Z(3) & train_para(:,2) <= Z(4));
sub_train_para = train_para(in_train_idx, 1:2);sub_train_H = train_H(in_train_idx);

in_BK_idx = find(BK_para(:,1) >= Z(1) & BK_para(:,1) <= Z(2) & ...
                 BK_para(:,2) >= Z(3) & BK_para(:,2) <= Z(4));
sub_BK_para = BK_para(in_BK_idx, 1:2);
sub_E_diff=E_diff(in_BK_idx);



% --- Step 2: 更小不规则四边形区域 Z2 内通过点挑选补充样本 ---
%[Z2_new_para, Z2_new_H,~] =local_add0523(sumdata, sub_train_para,sub_train_H,sub_BK_para,sub_E_diff,test_para, test_uq,V,Nmax,BK);
[new_test_para,new_test_uq,Z2_new_para, Z2_new_H,~] =local_add0621(m,sumdata, sub_train_para,sub_train_H,sub_BK_para,sub_E_diff,test_para, test_uq,V,Nmax,BK);

[~, diff_idx] = setdiff(test_para, new_test_para, 'rows');

%diff_idx = idx(idx > 0);
test_para=new_test_para;
test_uq=new_test_uq;
% figure
% plot(test_para(:,2),test_para(:,1),'r*')
% axis([0.1,0.9,0.1,0.4])

sub_train_para=[sub_train_para;Z2_new_para];sub_train_H=[sub_train_H;Z2_new_H];
% 合并新增样本
sub_test_idx = find(test_para(:,1) >= Z(1) & test_para(:,1) <= Z(2) & ...
                    test_para(:,2) >= Z(3) & test_para(:,2) <= Z(4));
sub_test_para = test_para(sub_test_idx, :);
new_train_para = [new_train_para; Z2_new_para];
new_train_H    = [new_train_H;    Z2_new_H];

% --- Step 3: Kriging预测 ---
if ~isempty(new_train_para)
    %x_train,y_train,x_test,uq_test,Z
    %sub_test_para,test_para
    [~, idx_in_test_para] = ismember(sub_test_para, test_para, 'rows');
    uq_test=test_uq(idx_in_test_para,:);
    [stest_H, dy_mf, ~, prediction_seconds] = ...
        MF_Kriging_uq2(sub_train_para, sub_train_H, sub_test_para,uq_test,Z);
    %[stest_H, dy_mf, ~] = MF_Kriging_uq(all_train_para, all_train_H, sub_test_para, Z);
    
    stest_uq = dy_mf; % 作为输出可根据需要返回
%     figure
%     plot3(sub_test_para(:,2),sub_test_para(:,1),stest_H,'r.')
%     hold on
%     plot3(sub_train_para(:,2),sub_train_para(:,1),sub_train_H,'b^')
%    subtrain= [sub_train_para, sub_train_H]
%    subtest=[sub_test_para,stest_H]
%    save('Subtest2',"subtest");
%     hold off
else
    stest_H=[];
    stest_uq=[];
    test_H=[];
    train_para=[];
    train_H=[];
end

end

