%% 最后一次迭代：离散背景点及其中的 41 相位置
% 先运行 sum_mainT0415_41，或者在工作区加载 SUM 和 m_list，再运行本文件。
% 输出 T_background，供 main_scft 使用；不修改 SUM 中的能量和训练集。
% 坐标顺序始终是 [chi, f_B]，绘图时横轴为 f_B、纵轴为 chi。
assert(exist('SUM','var')==1 && exist('m_list','var')==1, ...
    '请先运行主程序，或加载包含 SUM 和 m_list 的最后一次迭代数据。');

T_background = build_background(SUM, m_list, [0.01, 0.01]);
T_background.figure = draw_background(T_background);
% fprintf('\n最后一次迭代：%d 个有效背景位置，其中 41 相占 %d 个。\n', ...
%     numel(T_background.background_indices), numel(T_background.phase41_indices));
% disp(array2table(T_background.coordinates(T_background.phase41_indices,:), ...
%     'VariableNames', {'chi','f_B'}));

function background = build_background(history, phase_ids, background_step)
% 1. 对齐各相预测坐标，并用最低预测自由能确定最后一次迭代的相标签。
points = history{end,3};
energies = history{end,4};
phase_ids = phase_ids(:);
assert(numel(points)==numel(phase_ids), '相态编号与预测数据数量不一致。');
assert(nnz(phase_ids==4)==1 && nnz(phase_ids==41)==1, '需要相态 4 和 41。');
coordinates = cell(size(points));
for j = 1:numel(points)
    coordinates{j} = round(points{j}(:,1:2), 4);
end
all_points = unique(vertcat(coordinates{:}), 'rows');
all_energies = inf(size(all_points,1), numel(points));
for j = 1:numel(points)
    [~, location] = ismember(coordinates{j}, all_points, 'rows');
    values = energies{j}(:);
    assert(numel(values)==numel(location), '某一相的坐标和能量长度不一致。');
    valid = isfinite(values);
    all_energies(:,j) = accumarray(location(valid), values(valid), ...
        [size(all_points,1),1], @min, Inf);
end
[minimum_energy, phase_index] = min(all_energies, [], 2);
labels = phase_ids(phase_index);
labels(~isfinite(minimum_energy)) = 0;

% 2. 从细网格中提取步长为 0.01 的背景网格，不重新插值能量。
integer_points = round(all_points*1e4);
integer_step = round(background_step*1e4);
is_background = all(mod(integer_points, integer_step)==0, 2);
background = struct('coordinates',all_points, 'labels',labels, ...
    'phase_ids',phase_ids, 'background_step',background_step, ...
    'background_indices',find(is_background & labels~=0), ...
    'phase41_indices',find(is_background & labels==41));
end

function fig = draw_background(background)
% 3. 彩色点表示各相，黑色空心圆标出需要比较两相能量的 41 相位置。
phase_ids = [4,11,36,52,63,88,521,4110,41];
colors = [57 117 54;255 210 105;106 27 154;255 50 155;0 51 153; ...
    129 115 155;249 128 101;0 255 120;0 201 232]/255;
fig = figure('Color','white','Position',[80 80 760 560], ...
    'Name','Final iteration: discrete background points', ...
    'NumberTitle','off','Tag','T_SCFT_background');
ax = axes(fig); hold(ax,'on');
points = background.coordinates;
indices = background.background_indices;
for j = 1:numel(phase_ids)
    selected = indices(background.labels(indices)==phase_ids(j));
    scatter(ax,points(selected,2),points(selected,1),12,colors(j,:),'filled');
end
selected = background.phase41_indices;
scatter(ax,points(selected,2),points(selected,1),45,'k','LineWidth',0.7);
set(ax,'Units','normalized','Position',[.18 .18 .76 .72], ...
    'Box','on','Layer','top','LineWidth',1.5,'TickLength',[0 0], ...
    'FontName','Times New Roman','FontSize',24, ...
    'XTick',[.1 .3 .5 .7],'YTick',[.24 .36 .46]);
xlim(ax,[.1 .7]); ylim(ax,[.2 .46]);
xlabel(ax,'$f_B$','Interpreter','latex','FontSize',28);
ylabel(ax,'$\chi$','Interpreter','latex','FontSize',28,'Rotation',0);
title(ax,sprintf('Background points: %d phase-41 locations',numel(selected)), ...
    'Interpreter','none','FontSize',20);
drawnow;
end
