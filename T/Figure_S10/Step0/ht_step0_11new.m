%% 1. 环境准备与全局参数
%0114下，最新的可用的
clear; clc;
plot_dir = fileparts(mfilename('fullpath'));
output_dir = fullfile(plot_dir,'Singleresult0119');
if ~isfolder(output_dir), mkdir(output_dir); end

% 颜色配置（背景相图用）
color_base = [
    57,117,54; 255,210,105; 106,27,154; 255,50,155;
    0,51,153; 129,115,155; 249,128,101; 0,255,120; 0,201,232
    ] / 255;


sparse_dot=[0.400000000000000	0.260000000000000
    0.400000000000000	0.290000000000000
    0.400000000000000	0.350000000000000
    0.400000000000000	0.410000000000000
    0.400000000000000	0.440000000000000
    0.230000000000000	0.290000000000000
    0.170000000000000	0.350000000000000
    0.230000000000000	0.350000000000000
    0.630000000000000	0.350000000000000
    0.570000000000000	0.350000000000000
    0.230000000000000	0.410000000000000
    0.570000000000000	0.410000000000000
    0.570000000000000	0.290000000000000];


c_old = [1.00, 0.00, 0.00];
c_new = [1.00, 0.00, 0.00];   % pure redc_old = [0.10, 0.45, 0.95];
mk_valid   = 'o';
mk_invalid = 'o';

% % ====== 三类点（与前面保持一致） ======

% 统一大小：所有实心点一致，黄圈略大且贴边
ms_fill    = 60;    % 实心点统一大小（Exist/Nonexist/undata）
ring_scale = 1.28;   % 黄圈略大但贴边（1.25~1.35）
ms_ring    = ms_fill * ring_scale;


lw_fill = 1.5;       % 实心点线宽
lw_ring = 5.0;       % 黄圈更粗

jitXY = 0;           % 坐标抖动

%% 2. 加载数据
load(fullfile(plot_dir,'TSUM_sparse_grid0.mat'),'SUM');      iter4_SUM = SUM;

%% 3. 循环生成 9 张图 (背景全显，新增点带黄色圈标记)
mj=[4, 11, 36, 52, 63, 88, 521, 4110];

for j = 2%1:8
    Num=0;
    fig_j = figure('Position', [100, 100, 800*0.8, 600*0.8], 'Color', 'w');
    hold on;


    % --- B. 绘制训练点（只改样式，其余逻辑不动）---
    step2_data = iter4_SUM(:, :);
    Kiter = size(step2_data, 1);
    Kiter_before = 0;%size(bg_data, 1);  % 按你原写法，不改

    for k = 1:Kiter
        tp = []; np = [];
        if ~isempty(step2_data{k,1}) && size(step2_data{k,1},1) >= j, tp = step2_data{k,1}{j}; end
        tp=sparse_dot;
        xj = tp(:,2) + jitXY * randn(size(tp,1),1);
        yj = tp(:,1) + jitXY * randn(size(tp,1),1);
        zj = zeros(size(tp,1),1) + 1000;

        %[idxa,idxb]=ismember([xj,yj],sparse_dot,'rows');
        scatter3(yj, xj, zj, ms_fill, mk_valid, ...
            'MarkerEdgeColor', c_old, 'MarkerFaceColor', c_old, 'LineWidth', lw_fill);

        % scatter3(xj(idxa), yj(idxa), zj(idxa), ms_fill, mk_valid, ...
        %     'MarkerEdgeColor', c_old, 'MarkerFaceColor', c_old, 'LineWidth', lw_fill);

        %scatter3(xj(~idxa), yj(~idxa), zj(~idxa), ms_fill, mk_valid, ...
         %   'MarkerEdgeColor', c_new, 'MarkerFaceColor', c_new, 'LineWidth', lw_fill);
        if j==2
            newphase_chi=[0.4,0.4,0.46,0.46,0.28,0.28,0.24,0.24,0.24,0.24,0.24,0.24,0.24,0.26,0.26,0.26,0.26];
            newphase_f=[0.1,0.7,0.1,0.7,0.1,0.7,0.1,0.2,0.15,0.7,0.6,0.5,0.55,0.1,0.7,0.6,0.65];
            exist=[newphase_chi', newphase_f'];
            scatter3(exist(:,2), exist(:,1), 1200 * ones(size(exist,1),1), ms_fill, mk_valid, ...
                'MarkerEdgeColor',[0,0,0],'MarkerFaceColor',[0,0,0], 'LineWidth', lw_fill);
        end
        Num=Num+size(xj,1);


        % 3) 第一步稀疏点产生的不存在点（保持你原逻辑位置，不改，只改样式为黑色实心）
        if j ~= 2 && j ~= 9
            undata = load(fullfile(plot_dir,'sparse_grid_noexist',sprintf('noexist_point%d.mat',mj(j)))).noexist_points;

            xu = undata(:,2);
            yu = undata(:,1);
            zu = 1000*ones(size(undata,1),1);


            [idxa,idxb]=ismember([xu, yu],sparse_dot,'rows');

            scatter3(xu(idxa),  yu(idxa), zu(idxa), ms_fill, mk_valid, ...
                'MarkerEdgeColor', c_old, 'MarkerFaceColor', c_old, 'LineWidth', lw_fill);

            scatter3(xu(~idxa),  yu(~idxa), zu(~idxa), ms_fill, mk_valid, ...
                'MarkerEdgeColor', c_new, 'MarkerFaceColor', c_new, 'LineWidth', lw_fill);

             Num=Num+size(xu,1);
        end

        % %确定边界
        % if j==2
        %     %无效点
        %     un_Data=[0.240000000000000	0.10
        %         0.240000000000000   0.70
        %         0.240000000000000   0.60
        %         0.260000000000000   0.70
        %         0.26000 0.65
        %         ];
        %     Data=[0.26 0.6
        %         0.26 0.65
        %         0.24 0.5
        %         0.24 0.2
        %         0.24 0.15
        %         0.26 0.1
        %         0.28 0.1
        %         0.28 0.7
        %         0.46 0.1
        %         0.46 0.7];
        %     xu =  un_Data(:,2);
        %     yu =  un_Data(:,1);
        %     zu = 1000*ones(size( un_Data,1),1);
        %     scatter3(xu,  yu, zu, ms_fill, mk_valid, ...
        %         'MarkerEdgeColor', c_new, 'MarkerFaceColor', c_new, 'LineWidth', lw_fill);
        %     Num=Num+size(xu,1);
        % end
    end

    fprintf('状态 %d 的新增样本点是是个数是 %d\n', mj(j), Num);



    % --- C. 界面美化与导出（完全不动）---
    view(2); xlim([0.1 0.7]); ylim([0.2 0.46]);
    set(gca, 'Layer', 'top');

    xlabel('$f_B$', 'Interpreter', 'Latex', 'FontSize', 30);
    ylabel('$\chi$', 'Interpreter', 'Latex', 'FontSize', 30, 'Rotation', 0, ...
        'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle');

    set(gca, 'Box', 'on', 'LineWidth', 1.5, 'FontSize', 30, 'FontName', 'Times New Roman');
    set(gca, 'XTick', 0.1:0.2:0.7, 'YTick', [0.24, 0.36, 0.46]);
    set(gcf, 'Renderer', 'opengl');
    ax=gca;
    ax.TickLength = [0 0];   % 去掉x/y轴上的短横线

    saveName = fullfile(output_dir,sprintf('Phase_%d_FullSize_Cycled.png',j));

    exportgraphics(fig_j, saveName, 'Resolution', 600);
    % close(fig_j);
end

disp('所有相的图片已按原始大小生成完成。');
