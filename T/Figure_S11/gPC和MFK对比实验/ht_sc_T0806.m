global CODEX_ENABLE_STAGE_PLOTS
if exist('CODEX_ENABLE_STAGE_PLOTS', 'var') && isequal(CODEX_ENABLE_STAGE_PLOTS, false)
    return;
end

% colorp=[0.18 0.54 0.34
%     255/255 210/255 0/255
%     %0.8,0.3,0.3
%     0.6 0.2 0.8
%     %0 1 0.4
%     1 0 1
%     0 0 1
%     0 0 0
%     0 1 1
% 
%     0.0, 0.85, 0.15
%     255/255 150/255 0/255
%     0 1 1
%     ];

colorp=[
57 117 54 % 娣辩豢鑹?(#2E7D32)
255 210 105 % 娴呮鑹?
106 27 154 % 绱壊%36 (#9575CD)
255 50 155 %52 娴呯豢鑹?(#81C784)
0, 51, 153 %63瀹濊摑鑹?
129 115 155 % 88娴呯孩鑹?(#E57373)
249, 128, 101 % 521 (#6A1B9A)
0, 255, 120%4110
0 201 232 %41
% 姗欒壊 (#FFB74D)
]/ 255;

S_T_PARA=[];
S_T_H=[];
for k=1
    figure
    kj=1;
    for j=1:length(m_list)%[4,11,36,52,63,88,521,4110]%[4,11,36,41,52,63,88,521,4110,41]
        SUB_train_para=SC_SUM_TRAIN{j,k};
        SUB_train_H=SC_SUM_TRAINH_H{j,k};
        test_para=SC_TEST_PARA{j,k};
        test_H=SC_TEST_H{j,k};
        %plot3(SUB_train_para(:,2),SUB_train_para(:,1),-SUB_train_H,'^','Color',colorp(j,:))
        hold on
        plot3(test_para(:,2),test_para(:,1),-test_H,'.','Color',colorp(kj,:), 'MarkerSize', 6)
        S_T_PARA=[S_T_PARA;SUB_train_para];
        S_T_H=[S_T_H;SUB_train_H];
        size_para= size(SUB_train_para)
        kj=kj+1;
    end
%     S_T_PARA=SUB_train_para;
%     S_T_H=SUB_train_H;

%     [S_T_PARA,ID1]=unique(S_T_PARA,'rows');
%     S_T_H=S_T_H(ID1);
hold on
if ~isempty(S_T_PARA)
    %plot3(S_T_PARA(:,2),S_T_PARA(:,1),6*ones(length(S_T_PARA),1),'k^','LineWidth',1)
    size_par_all=size(S_T_PARA)
    %title(num2str(k))
    view(0, 90)
end
end
