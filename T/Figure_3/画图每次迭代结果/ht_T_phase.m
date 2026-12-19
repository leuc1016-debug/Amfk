%% 给定训练点下

% Produce Figure 3(b)-(g) as six independent figures.
plot_dir = fileparts(mfilename('fullpath'));
outdir = fullfile(plot_dir,'Result_Figure3');
if ~isfolder(outdir), mkdir(outdir); end
figure_handles = gobjects(1,6);
phase_plot_points = cell(6,9);
phase_plot_energies = cell(6,9);
panel_labels = {'(b)','(c)','(d)','(e)','(f)','(g)'};
for iter=0:5
    giveb = load(fullfile(plot_dir,sprintf('TSUM0912_%d.mat', iter)),'SUM');
    % giveb = load('SUM1127_97.mat');
    %giveb = load('SUMTRAIN34.mat');
    giveb=giveb.SUM;
    %giveb{4, 6}{9, 1}=[];
    colorp=[
        57   117 54  % 深绿色 (#2E7D32)
        255 210 105 % 浅橙色
        106  27 154  % 紫色%36   (#9575CD)
        255 50 155  %52 浅绿色 (#81C784)
        0, 51, 153  %63宝蓝色
        129 115 155  % 88浅红色 (#E57373)
        249, 128, 101  % 521 (#6A1B9A)
        0, 255, 120%4110
        0   201 232 %41


        % 橙色   (#FFB74D)
        ]/ 255;


    S_T_PARA=[];
    S_T_H=[];
    old_S_T_PARA=[];

    alltrain_chi=[0.24;0.28;0.36;0.4;0.46];
    findL=[0.1125;0.1;0.1;0.1;0.1];
    findR=[0.5875;0.7;0.7;0.7;0.7];








    for k=size(giveb,1)
        sum_train_para=giveb{k,1};sum_train_H=giveb{k,2};
        sum_test_para=giveb{k,3};sum_test_H=giveb{k,4};
        %figure
        fig1=figure('Color','white','Position',[100,100,640,480]);
        figure_handles(iter+1)=fig1; % 设置窗口大小，单位为像素
        kj=1;
        for j=1:9%[4,11,36,41,52,63,88,521,4110]
            SUB_train_para=sum_train_para{j};
            SUB_train_H=sum_train_H{j};

            alltest_para=sum_test_para{j};
            alltest_H=sum_test_H{j};
            alltest_chi=unique(alltest_para(:,1));
            alltest_f=unique(alltest_para(:,2));

            bL=findL;bR=findR;
            test_chi=alltest_chi(find(alltest_chi<=max(alltrain_chi)&alltest_chi>=min(alltrain_chi)));
            L=interp1(alltrain_chi,bL,test_chi,'linear');
            R=interp1(alltrain_chi,bR,test_chi,'linear');
            %选择test_para
            test_para=[];
            alltest_f=round(alltest_f,4);R=round(R,4);L=round(L,4);

            stest_para=alltest_para;stest_H=alltest_H;

            if iter==5
                if j==1
                    idx=find(stest_para(:,1)<0.25);
                    stest_para(idx,:)=[];
                    stest_H(idx)=[];
                end
                if j==9
                    idx=find(stest_para(:,1)>0.25);
                    stest_para(idx,:)=[];
                    stest_H(idx)=[];
                end
            end


            phase_plot_points{iter+1,j}=stest_para;
            phase_plot_energies{iter+1,j}=stest_H;
            hold on
            plot3(stest_para(:,2),stest_para(:,1),-stest_H,'.','Color',colorp(kj,:))
            S_T_PARA=[S_T_PARA;SUB_train_para];
            sub_size_para=size(SUB_train_para);
            S_T_H=[S_T_H;SUB_train_H];
            kj=kj+1;
        end
        hold on


    end

    hold on


    Chi_min=[]; Chi_max=[]; F_min=[]; F_max=[];
    if iter==0
        Chi_min = [0.24, 0.24, 0.24];
        Chi_max = [0.46, 0.46, 0.46];
        F_min = [0.18, 0.4, 0.555];
        F_max = [0.36, 0.55, 0.7];%0.36
    elseif iter==1
        Chi_min = [0.24, 0.24, 0.24,0.35,0.24,0.35];
        Chi_max = [0.46, 0.35, 0.46,0.46,0.3,0.46];
        F_min = [0.28, 0.44, 0.5,0.445,0.6,0.18];
        F_max = [0.4, 0.5, 0.6,0.5,0.65,0.27];%0.36
    elseif iter==2
        Chi_min = [0.24, 0.291,0.24,0.27,0.24];%0.34
        Chi_max = [0.29, 0.46,0.4,0.40,0.27];
        F_min = [0.52, 0.549,0.247,0.31,0.303];
        F_max = [0.60, 0.609,0.30,0.406,0.40];%0.4
    elseif iter==3
        Chi_min = [0.25,0.33];
        Chi_max = [0.33,0.40];
        F_min = [0.31,0.30];
        F_max = [0.40,0.383];%0.4
    end


    for k = 1:numel(Chi_min)
        x = [F_min(k), F_max(k), F_max(k), F_min(k), F_min(k)];
        y = [Chi_min(k), Chi_min(k), Chi_max(k), Chi_max(k), Chi_min(k)];
        z = 10 * ones(size(x));

        %plot3(x, y, z, 'r-', 'LineWidth', 2);
    end




    ht_T_boundary_new
    a=0.1;b=0.7;c=0.20;d=0.46;
    % yh1=plot3([b,b],[c,d],[10,10],'k-');
    % yh2=plot3([a,b],[d,d],[10,10],'k-');
    % yh3=plot3([a,a],[c,d],[10,10],'k-');
    xlim([0.1 0.7]);
    ylim([0.2 0.46]);
    xlabel('$f_B$','Interpreter', 'Latex', 'FontName', 'Times New Roman', 'FontSize', 30);
    ylabel('$\chi$','Interpreter', 'Latex', 'FontName', 'Times New Roman',...
        'FontSize',30,'Rotation',0);
    % set(yh1, 'LineWidth', 1.5); % 设置 yh1 的线条粗细
    % set(yh2, 'LineWidth', 1.5); % 设置 yh2 的线条粗细
    % set(yh3, 'LineWidth', 1.5);
    set(gca, 'XTick',[0.1 0.3 0.5 0.7], 'XTickLabel', {'0.1','0.3','0.5','0.7'},'FontName', 'Times New Roman','FontSize',30);
    set(gca, 'YTick',[0.24  0.36 0.46 ], 'YTickLabel', {'0.24','0.36','0.46'},'FontName', 'Times New Roman','FontSize',30);
    set(gca, 'LineWidth', 1.5);
    ax = gca;
    box(ax, 'on');            % 显示四周边框
    ax.LineWidth = 2;        % 边框粗细，可调整为 1.5、2、3
    ax.TickLength = [0 0];   % 去掉短刻度线，保留刻度数字
    ax.Layer = 'top';
    view(ax,0,90);
    set(ax,'Units','normalized','Position',[0.19,0.25,0.76,0.69]);
    set(ax.XLabel,'Units','normalized','Position',[0.5,-0.22,0], ...
        'HorizontalAlignment','center','VerticalAlignment','middle');
    set(ax.YLabel,'Units','normalized','Position',[-0.16,0.5,0], ...
        'HorizontalAlignment','center','VerticalAlignment','middle');
    % text(ax,0.69,0.209,7,panel_labels{iter+1},'Interpreter','latex', ...
    %     'FontSize',22,'HorizontalAlignment','right','VerticalAlignment','bottom', ...
    %     'Tag','panel_label');
    if iter<5
        stem=sprintf('T_phase_k%d_%c',iter,'b'+iter);
        display_name=sprintf('T phase diagram: k = %d',iter);
    else
        % Preserve the existing iter==5 display rule for the corrected result.
        stem='T_phase_corrected_g';
        display_name='T phase diagram: corrected result';
    end
    set(fig1,'Name',display_name,'NumberTitle','off','Tag','T_Figure3_result', ...
        'UserData',struct('data_file',sprintf('TSUM0912_%d.mat',iter),'panel',panel_labels{iter+1}));
    drawnow;
    exportgraphics(fig1,fullfile(outdir,[stem,'.png']),'Resolution',300);
    savefig(fig1,fullfile(outdir,[stem,'.fig']));
    fprintf('Saved %s\n',fullfile(outdir,[stem,'.png']));

end

%exportgraphics(fig1, ['rectangular_sparse_gridphase' num2str(iter) '.png']);
