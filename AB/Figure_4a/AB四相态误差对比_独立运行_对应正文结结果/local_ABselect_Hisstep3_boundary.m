%% AMFK-gPC 随机测试点误差图（4相 × 3迭代）
%close all; clc;

% -------------------- 1) Load data --------------------
%giveb = load('./Data/ABSUM2_0710.mat').SUM;
% Legacy workstation-specific path omitted from the release copy.
%giveb = load('./Step2/AB0209_step2').SUM;
giveb = load('ABSUM0407_STEP2').SUM;


% -------------------- 2) Settings --------------------
K_to_plot = [1, 2, 3, 5];                         % L, DG, S, C (按你的数据编号)
phase_labels = {' L', ' DG', ' BCC', ' C'};
iter_end_indices = [1, 6, size(giveb,1)];         % 1st / 2nd / 3rd
iter_legend = { ...
    '$k=0$', ...
    '$k=1$', ...
    '$k=2$' ...
};

colorp = [250, 128, 114;
    255,   0,   0;
    50, 205,  50;
    0, 255,   0;
    204, 153, 204] ./ 255;
% iter_color = [
%     0.00, 0.45, 0.70;   % Blue   — 1st Iter
%     0.90, 0.60, 0.00;   % Orange — 2nd Iter
%     0.35, 0.70, 0.90    % Cyan   — 3rd Iter
%     ];
iter_color = [
    0.12, 0.47, 0.71;   % Deep blue
    1.00, 0.50, 0.05;   % Orange
   0.40, 0.55, 0.25    % Green
];

sampleN = 10;

% -------------------- 3) Compute error_matrix (3×4) --------------------
num_iters  = numel(iter_end_indices);
num_phases = numel(K_to_plot);
error_matrix = nan(num_iters, num_phases);

for p = 1:num_phases
    K = K_to_plot(p);

    % 每个相各自抽 20 个随机点
    % fix_point = load(['errpoint' num2str(K) '.mat']).fix_point;
    % idx = randperm(size(fix_point,1), min(sampleN, size(fix_point,1)));
    % sample_para = fix_point(idx, 1:2);   % 只取参数 [chi,f]
    if K==5
        sample_para=load(['localall_fixbd0407_sample_para0210' num2str(K) '.mat']).sample_para;
    elseif K==3
        sample_para=load(['local2_fixbd0407_sample_para0210' num2str(K) '.mat']).sample_para;
    elseif K==1||2
        sample_para=load(['local1_fixbd0407_sample_para0210' num2str(K) '.mat']).sample_para;
    end

    if K==1
        sample_para=sample_para(1:10,:);
    else
        sample_para=sample_para(10:19,:);
    end
    size(sample_para)
    % sample_para2=load(['local2_fixbd0407_sample_para0210' num2str(K) '.mat']).sample_para;
    % sample_para=[sample_para1; sample_para2];
    % 3个迭代
    for i = 1:num_iters
        iter_data = giveb(iter_end_indices(i), :);
        error_matrix(i, p) = calculate_iter_error(iter_data, K, sample_para);
    end
end

% log轴不能有0
error_matrix(error_matrix<=0) = NaN;

% -------------------- 4) Plot: 4 groups × 3 bars --------------------
figure('Position', [100, 100, 1100*0.96, 650*0.96], 'Color', 'w'); hold on;
ax_main = gca;
group_width = 0.75;
bar_width = group_width / num_iters;
offsets = ((1:num_iters) - (num_iters+1)/2) * bar_width;

h_bars = gobjects(1, num_iters);

for i = 1:num_iters
    alpha_val = 0.3 + (i/num_iters)*0.6;     % 迭代用透明度区分
    x_pos = (1:num_phases) + offsets(i);

    for p = 1:num_phases
        K = K_to_plot(p);
        y = error_matrix(i, p);

        h = bar(x_pos(p), y, bar_width, ...
            'FaceColor', iter_color(i,:), ...
            'FaceAlpha', alpha_val, ...
            'EdgeColor', iter_color(i,:), ...
            'LineWidth', 1.1);

        if p == 1
            h_bars(i) = h;   % 用于图例：每个迭代取一个代表
        end
    end
end

box on; grid off;
set(gca, 'YScale', 'log', 'Layer', 'top', 'LineWidth', 2);
%set(gca, 'TickLength', [0 0]);
set(gca, 'XTick', 1:num_phases, 'XTickLabel', phase_labels, ...
    'FontName', 'Times New Roman', 'FontSize', 33);
% set(gca, 'YTick', [1E-4,1E-3,1E-2,1E-1], 'YTickLabel', [10^{-4},10^{-3,10^{-2},10^{-1}}], ...
%     'FontName', 'Times New Roman', 'FontSize', 30);
set(gca, 'YTick', [1E-4, 1E-3, 1E-2, 1E-1], ...
         'YTickLabel', {'10^{-4}', '10^{-3}', '10^{-2}', '10^{-1}'}, ...
         'FontName', 'Times New Roman', 'FontSize', 33);

ylabel('$\mathcal{E}^{\mathrm{FE}}$', 'Interpreter', 'latex', 'FontName', 'Times New Roman', 'FontSize', 33, 'Rotation', 0, 'HorizontalAlignment', 'right', 'VerticalAlignment', 'middle');

% 如果你想固定 y 范围就保留，不想就注释
 ylim([1e-4, 3*1e-1]);

lgd=legend(h_bars, iter_legend, 'Location', 'northwest', ...
    'FontName', 'Times New Roman', 'FontSize', 25, 'Box', 'off','Interpreter','latex','Box','on');
lgd.Location = 'northeast';   % 右上角
lgd.Units = 'normalized';     % 用归一化坐标
lgd.Position(1) = 0.84;       % 向右推（0.65~0.75 微调）
lgd.Position(2) = 0.736;       % 向上推（0.70~0.85 微调）

ax = gca;
max_offset = max(abs(offsets)) + bar_width/2;
pad = 0.06;   % 推荐 0.04 ~ 0.08 之间微调
xlim([1 - max_offset - pad, num_phases + max_offset + pad]);

% ===== 统一 figure 大小（两张图必须一样）=====
set(gcf, 'Units','pixels', 'Position',[100 100 1100 650], 'Color','w');

% ===== 统一 axes 内框位置（关键）=====
ax = gca;
set(ax, 'Units','normalized');

% 这四个数 [left bottom width height] 你两张图都用同一套
%ax.Position = [0.12 0.14 0.80 0.78];
lockMainAxesBox(ax_main, [0.32 0.26 0.67 0.65]);
%lockMainAxesBox(ax_main, [0.12 0.14 0.80 0.78]);
%exportgraphics(gcf, './Result/ABtesterr_4phases.png.png', 'Resolution', 300, 'BackgroundColor', 'none');
%exportgraphics(gcf, './Result0405/ABtesterr_4phases.png', 'Resolution', 300);
disp('Done: saved to ./Result0405/ABtesterr_4phases.png');

% ========================================================================
% Local function: compute error for one iteration and one phase K
% ========================================================================
function er = calculate_iter_error(iter_data, K, sample_para)
    stest_para = iter_data{3}{K};   % test parameters (Ntest×2)
    stest_H    = iter_data{4}{K};   % predicted H for stest_para

    %alldata = load(['./Data/SUM_DATA_', num2str(K), '.mat']).Data; % [chi f H]
    alldata = load(['./Data/newSUM_DATA_', num2str(K), '.mat']).Data;
    all_para = round(alldata(:,1:2),4);
    all_H    = alldata(:,3);

    % sample_para ∩ stest_para
    [C, ~, ib_t] = intersect(round(sample_para,4), round(stest_para,4), 'rows', 'stable');
    if isempty(C), er = NaN; return; end
    H_test = stest_H(ib_t);

    % C ∩ alldata
    [~, ia_c, ib_a] = intersect(round(C,4), all_para, 'rows', 'stable');
    if isempty(ia_c), er = NaN; return; end

    % align
    H_test = H_test(ia_c);
    H_true = all_H(ib_a);

    % % keep your special case if needed
    % if K == 5 && numel(H_true) > 1
    %     H_true = H_true(2:end);
    %     H_test = H_test(2:end);
    % end

    %er = norm(H_test - H_true, 2) / numel(H_true);
    %er = norm(H_test - H_true, 2) / norm(H_true, 2);
    %er = norm(H_test - H_true, 2) / sqrt(numel(H_true));
    er = sqrt(mean((H_test - H_true).^2));
end


function lockMainAxesBox(ax_main, boxPos)
% 目的：让主坐标轴(ax_main)的“黑色内框”在画布里位置/大小完全一致
% boxPos = [L B W H] (normalized)，两张图用同一套即可

if nargin < 2
    boxPos = [0.12 0.14 0.80 0.78];
end

set(ax_main, 'Units','normalized');

% 先更新排版，使 TightInset 稳定（ylabel/legend等都会影响）
drawnow;

ti = ax_main.TightInset;   % [left bottom right top] normalized

% 由“目标内框 boxPos”反推外框 Position
outer = [ ...
    boxPos(1) - ti(1), ...
    boxPos(2) - ti(2), ...
    boxPos(3) + ti(1) + ti(3), ...
    boxPos(4) + ti(2) + ti(4)];

ax_main.Position = outer;
ax_main.ActivePositionProperty = 'position';
end
