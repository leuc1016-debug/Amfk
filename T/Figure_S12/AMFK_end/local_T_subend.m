% Figure S12 entry: generate panels (a), (b), and (c) from saved results.
plot_dir=fileparts(mfilename('fullpath'));
output_dir=fullfile(fileparts(plot_dir),'Result_S12');
if ~isfolder(output_dir),mkdir(output_dir);end
%% 给定训练点下

%figure
iter=4;
giveb = load(fullfile(plot_dir,sprintf('TSUM0912_%d.mat',iter)),'SUM');
giveb=giveb.SUM;
%giveb{4, 6}{9, 1}=[];  
% colorp=[
%     57   117 54  % 深绿色 (#2E7D32)
%     255 210 105 % 浅橙色
%     106  27 154  % 紫色%36   (#9575CD)
%     255 50 155  %52 浅绿色 (#81C784)
%     0, 51, 153  %63宝蓝色
%     129 115 155  % 88浅红色 (#E57373)
%     249, 128, 101  % 521 (#6A1B9A)
%     0, 255, 120%4110
%     0   201 232 %41
% 
% 
%     % 橙色   (#FFB74D)
%     ]/ 255;

color_base = [
    57,117,54; 255,210,105; 106,27,154; 255,50,155; 
    0,51,153; 129,115,155; 249,128,101; 0,255,120; 0,201,232
] / 255;
  alpha_factor = 0.35;
 bg_colors = color_base + (1 - color_base) * (1 - alpha_factor);

 colorp = bg_colors;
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
    fig1=figure('Position', [100, 100, 800*0.8, 600*0.8]); % 设置窗口大小，单位为像素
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
           
        tol = 1e-10;
        chi_bg = stest_para(:,1);
        fb_bg = stest_para(:,2);

        keep = chi_bg >= 0.24-tol & chi_bg <= 0.46+tol ...
            & fb_bg >= 0.1-tol & fb_bg <= 0.7+tol;

        left_sel = chi_bg >= 0.24-tol & chi_bg < 0.26;
        left_fb = pchip([0.24,0.26], [0.1775,0.1], chi_bg(left_sel));
        keep(left_sel) = keep(left_sel) & fb_bg(left_sel) >= left_fb-tol;

        right_sel = chi_bg >= 0.24-tol & chi_bg < 0.29;
        right_fb = pchip([0.24,0.25,0.26,0.29], ...
            [0.522,0.622,0.65625,0.7], chi_bg(right_sel));
        keep(right_sel) = keep(right_sel) & fb_bg(right_sel) <= right_fb+tol;

        stest_para = stest_para(keep,:);
        stest_H = stest_H(keep);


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


        hold on
        plot3(stest_para(:,2),stest_para(:,1),-stest_H,'.','Color',colorp(kj,:))
        S_T_PARA=[S_T_PARA;SUB_train_para];
        sub_size_para=size(SUB_train_para)
        S_T_H=[S_T_H;SUB_train_H];
        kj=kj+1;
    end
    hold on


end

hold on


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
elseif iter==4
% Chi_min = [0.36, 0.267, 0.25, 0.25, 0.3,  0.336, 0.367];
% Chi_max = [0.36, 0.267, 0.3,  0.3,  0.32, 0.343, 0.375];
% F_min   = [0.34, 0.322, 0.3,  0.355,0.308,0.32,  0.31];
% F_max   = [0.34, 0.322, 0.35, 0.38, 0.34, 0.34,  0.325];

Chi_min = [0.36,  0.25, 0.25, 0.29,  0.336, 0.365,0.245];
Chi_max = [0.36,  0.28,  0.3,  0.32, 0.343, 0.375,0.30];
F_min   = [0.34,  0.305,  0.35,0.308,0.324,  0.315,0.39];
F_max   = [0.34,  0.34, 0.385, 0.34, 0.338,  0.33,0.405];
end


for k = 1:numel(Chi_min)
    if abs(F_max(k) - F_min(k)) < tol && ...
       abs(Chi_max(k) - Chi_min(k)) < tol

        plot3(F_min(k), Chi_min(k), 10, 'ro', ...
            'MarkerFaceColor', 'r', 'MarkerSize', 6);
    else
        x = [F_min(k), F_max(k), F_max(k), F_min(k), F_min(k)];
        y = [Chi_min(k), Chi_min(k), Chi_max(k), Chi_max(k), Chi_min(k)];
        z = 10 * ones(size(x));

        plot3(x, y, z, 'r-', 'LineWidth', 2);
    end
end




%ht_T_boundary_new
a=0.1;b=0.7;c=0.20;d=0.46;
% yh1=plot3([b,b],[c,d],[10,10],'k-');
% yh2=plot3([a,b],[d,d],[10,10],'k-');
% yh3=plot3([a,a],[c,d],[10,10],'k-');
xlim([0.1 0.7]);
ylim([0.2 0.46]);
xlabel('$f_B$','Interpreter', 'Latex', 'FontName', 'Times New Roman', 'FontSize', 30);
ylabel('$\chi$','Interpreter', 'Latex', 'FontName', 'Times New Roman',...
    'FontSize', 30,'Rotation', pi/2);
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


%savefig(fig1,['rectangular_sparse_gridphase' num2str(iter) '.fig'])
%exportgraphics(fig1,['rectangular_sparse_gridphase' num2str(iter) '.png']);

% Region numbering follows the published top-to-bottom order.
region_ids=[2 5 6 4 3 1 7];
label_f=[.348 .3225 .3675 .324 .342 .334 .3975];
label_chi=[.360 .265 .275 .305 .340 .371 .2725];
for label_index=1:numel(region_ids)
    text(label_f(label_index),label_chi(label_index),11, ...
        num2str(region_ids(label_index)),'FontName','Times New Roman', ...
        'FontSize',18,'HorizontalAlignment','center', ...
        'VerticalAlignment','middle','Color','k','Tag','S12RegionLabel');
end
setappdata(fig1,'SourceData',fullfile(plot_dir,'TSUM0912_4.mat'));

% Figure S12 output: consistent axes and sufficient label margins.
set(fig1,'Color','w','Units','pixels','Position',[100 100 640 480], ...
    'Name','Figure S12 (a)','NumberTitle','off','Tag','T_Figure_S12_a');
ax=get(fig1,'CurrentAxes');
set(ax,'Units','normalized','Position',[.20 .20 .76 .74], ...
    'FontName','Times New Roman','FontSize',24,'LineWidth',1.5, ...
    'TickLength',[0 0],'Box','on','Layer','top');
view(ax,0,90);xlim(ax,[.1 .7]);ylim(ax,[.2 .46]);
xlabel(ax,'$f_B$','Interpreter','latex','FontSize',30);
yl=ylabel(ax,'$\chi$','Interpreter','latex','FontSize',30,'Rotation',0, ...
    'HorizontalAlignment','right','VerticalAlignment','middle');
set(yl,'Units','normalized','Position',[-.19 .5 0]);
% text(ax,.98,.04,'(a)','Units','normalized','FontName','Times New Roman', ...
%     'FontSize',22,'HorizontalAlignment','right','VerticalAlignment','bottom', ...
%     'Tag','S12PanelLabel');
set(fig1,'PaperPositionMode','auto','InvertHardcopy','off');
drawnow;
print(fig1,fullfile(output_dir,'Figure_S12_a.png'),'-dpng','-r300');
savefig(fig1,fullfile(output_dir,'Figure_S12_a.fig'));

% The original smoothing plotter below generates the two refinement panels.
run(fullfile(plot_dir,'ht_T_phase_Smooth.m'));
fprintf('Figure S12 panels saved to: %s\n',output_dir);
