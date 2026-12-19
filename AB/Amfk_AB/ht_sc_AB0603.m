colorp=[250,128,114;
    %255,153,18;%153
    255,0,0
    50,205,50;
    %160,32,240;
    0,255,0
    204,153,204]./255;
S_T_PARA=[];
S_T_H=[];
%for k=1
    figure
    for j=[1:3,5]
        SUB_train_para=SC_SUM_TRAIN{j};
        SUB_train_H=SC_SUM_TRAIN_H{j};
%         test_para=SC_TEST_PARA{j};
%         test_H=SC_TEST_H{j};

        test_para=SUM{end,   3}{j};
        test_H=SUM{end,   4}{j};
        
        if j==3
            idx=find(test_para(:,2)==0.5&test_para(:,1)<=0.13&test_para(:,1)>=0.1);
            test_para(idx,:)=[];
            test_H(idx,:)=[];
        end



        %plot3(SUB_train_para(:,2),SUB_train_para(:,1),-SUB_train_H,'^','Color',colorp(j,:))
        hold on

        plot3(test_para(:,2),test_para(:,1),-test_H,'.','Color',colorp(j,:))
        hold on
        plot3(1-test_para(:,2),test_para(:,1),-test_H,'.','Color',colorp(j,:))
         S_T_PARA=[S_T_PARA;SUB_train_para];
         S_T_H=[S_T_H;SUB_train_H];
          size_para=  size(SUB_train_para)
    end
%     S_T_PARA=SUB_train_para;
%     S_T_H=SUB_train_H;

%     [S_T_PARA,ID1]=unique(S_T_PARA,'rows');
%     S_T_H=S_T_H(ID1);
    hold on
    % plot3(S_T_PARA(:,2),S_T_PARA(:,1),-S_T_H,'k^','LineWidth',1) % Hide diagnostic samples.
    size_par_all=size(S_T_PARA)
    %title(num2str(k))
   
%end
% hold on
% plot3(alltest_para(:,2),alltest_para(:,1),-4*ones(length(alltest_para),1),'.','Color','blue')
view(0, 90)
% hold on
% ht_boundary
