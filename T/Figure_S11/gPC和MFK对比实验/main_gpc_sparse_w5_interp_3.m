%% 二维稀疏配点 -> 能量插值 -> 全局 gPC -> 预测相图
clear
clc

%% 1. 文件目录及工具箱
script_dir = fileparts(mfilename('fullpath'));
cd(script_dir);
% Shared toolboxes are stored in the archive T directory.
toolbox_root = fileparts(fileparts(script_dir));
addpath(genpath(fullfile(toolbox_root,'UQLab_Rel2.1.0')));
addpath(genpath(fullfile(script_dir,'sparse_grid_tools')));
data_dir = script_dir;       % 使用当前目录中的 Data相态编码_5.mat
output_dir = fullfile(script_dir, 'gPC_sparse_w5_results', datestr(now,'yyyymmdd_HHMMSS'));
uqlab;
mkdir(output_dir);

%% 2. 参数设置（w 控制配点数，不改变 gPC 的二阶多项式设置）
N = 2;
w = 5;                       % 全局参数域生成同一套 89 个候选配点
xa = 0.24; xb = 0.46;
ya = 0.1;  yb = 0.7;
dchi = 0.002; df = 0.002;     % 相图预测网格间距
m_list = [4, 11, 36, 52, 63, 88, 521, 4110, 41];
phase_names = {'Squ','Sme','Tri','Pen','Hex','Hex8','D-Pen','Hex10','Dia'};
AL = load('Boundary_L.mat').L;
AR = load('Boundary_R.mat').R;


%Gpc-MLIST
BoundaryL=[0.46,0.1;0.35,0.1;0.288,0.1;0.2647,0.1;0.2525,0.1;0.24,0.18980985];
BoundaryR=[0.46,0.7;0.35,0.7;0.2864,0.7;0.264194,0.6518505;0.2600345,0.632379;0.24516,0.573205];

[CHI, F] = ndgrid(xa:dchi:xb, ya:df:yb);
alltest_para = [CHI(:), F(:)];  % 第一列 chi，第二列 f_B

sparse_para_global = T_global_sparse89(xa,xb,ya,yb,w);
SC_SUM_TRAIN = cell(9,1);
SC_SUM_TRAINH_H = cell(9,1);
SC_TEST_PARA = cell(9,1);
SC_TEST_H = cell(9,1);
H_all = inf(size(alltest_para,1),9);
active_phases = [];
point_counts = zeros(9,3);    % 候选配点数、有效训练点数、预测点数

for i = 1:9
    m = m_list(i);
    filename = fullfile(data_dir, sprintf('Data%d_5.mat',m));
    if ~isfile(filename)
        fprintf('缺少 Data%d_5.mat，跳过 %s，不使用其他目录替代。\n',m,phase_names{i});
        continue
    end

    %% 3. 读取本相态原始能量数据
    loaded = load(filename);
    data = loaded.(sprintf('data%d',m));
    data = data(all(isfinite(data(:,1:3)),2),:);
    [data_para, ia] = unique(data(:,1:2),'rows','stable');
    data_H = data(ia,3);

    %% 4. 使用同一套全局稀疏配点，各相态仅做筛选
    Z = [xa, xb, AL(m), AR(m)];
    sparse_para = sparse_para_global; % No phase-specific rescaling.

    %% 5. 自然邻域插值；凸包外不外推，无法插值的点不用于训练
    energy_interp = scatteredInterpolant(data_para(:,1),data_para(:,2),data_H,'natural','none');
    sparse_H = energy_interp(sparse_para(:,1),sparse_para(:,2));
    boundary_valid = sparse_para(:,2)>=AL(m) & sparse_para(:,2)<=AR(m);
    valid = boundary_valid & isfinite(sparse_H);
    train_para = sparse_para(valid,:);
    train_H = sparse_H(valid);
    A = [ones(size(train_H)),train_para,train_para.^2,prod(train_para,2)];
    assert(size(train_para,1)>=6 && rank(A)==6,'相态%d的有效点不足以构造二阶gPC',i);

    %% 6. 全局 gPC（与原 AB 方法相同）；只在有插值数据支持的区域画图
    if m == 11
        % Phase 11: prescribed chi-dependent test boundaries, not data hull.
        boundary_left = sortrows(BoundaryL,1);
        boundary_right = sortrows(BoundaryR,1);
        left_f = interp1(boundary_left(:,1),boundary_left(:,2),alltest_para(:,1),'pchip','extrap');
        right_f = interp1(boundary_right(:,1),boundary_right(:,2),alltest_para(:,1),'pchip','extrap');
        left_f = max(ya,left_f);
        right_f = min(yb,right_f);
        mask = alltest_para(:,2)>=left_f & alltest_para(:,2)<=right_f;
    else
        mask = alltest_para(:,2)>=Z(3) & alltest_para(:,2)<=Z(4);
        mask = mask & isfinite(energy_interp(alltest_para(:,1),alltest_para(:,2)));
    end
    test_para = alltest_para(mask,:);
    test_H = gPC_le(train_para,train_H,Z,test_para);
    assert(all(isfinite(test_H)),'预测值出现非有限数');
    SC_SUM_TRAIN{i} = train_para;
    SC_SUM_TRAINH_H{i} = train_H;
    SC_TEST_PARA{i} = test_para;
    SC_TEST_H{i} = test_H;
    H_all(mask,i) = test_H;
    active_phases(end+1) = i;
    point_counts(i,:) = [size(sparse_para,1),size(train_para,1),size(test_para,1)];
    save(fullfile(output_dir,sprintf('phase%d_training.mat',i)), ...
        'sparse_para','sparse_H','valid','train_para','train_H','Z','filename','sparse_para_global','boundary_valid');
    fprintf('%s：89个候选点，%d个有效插值训练点。\n',phase_names{i},size(train_para,1));
end

%% 7. 比较预测能量，能量最小的相态作为稳定相态
assert(~isempty(active_phases),'没有可用的相态数据');
[minimum_H, phase_index] = min(H_all,[],2);
covered = isfinite(minimum_H);
% 与 mainmfk 相同：预测能量俯视图，再叠加原有边界曲线。
ht_sc_T0806
ht_T_boundary_new
set(gcf, 'WindowStyle', 'normal');
movegui(gcf, 'southwest');

%% Figure style: reproduce_training_samples.m and reference panel.
fig = gcf;
ax = gca;
% Cover gaps between phase markers on the 0.002 prediction grid.
set(findobj(ax, 'Type', 'line', 'Marker', '.'), 'MarkerSize', 10);
set(fig, 'WindowStyle', 'normal', 'Color', 'white', ...
    'Units', 'pixels', 'Position', [100, 100, 640, 480], ...
    'Renderer', 'opengl');
set(ax, 'Units', 'normalized', 'Position', [.20, .20, .76, .74]);
view(ax, 0, 90);
xlim(ax, [.1, .7]);
ylim(ax, [.2, .46]);
set(ax, 'XTick', .1:.2:.7, 'YTick', [.24, .36, .46], ...
    'FontName', 'Times New Roman', 'FontSize', 24, ...
    'Box', 'on', 'LineWidth', 1.5, 'TickLength', [0, 0], ...
    'Layer', 'top', 'XGrid', 'off', 'YGrid', 'off', 'ZGrid', 'off');
xlabel(ax, '$f_B$', 'Interpreter', 'latex', 'FontSize', 30);
yl = ylabel(ax, '$\chi$', 'Interpreter', 'latex', 'FontSize', 30, ...
    'Rotation', 0, 'HorizontalAlignment', 'right', ...
    'VerticalAlignment', 'middle');
set(yl, 'Units', 'normalized', 'Position', [-.19, .5, 0]);
% Keep the saturated phase colors and black boundaries from the plot scripts.
set(fig, 'PaperPositionMode', 'auto', 'InvertHardcopy', 'off');




%% 8. 保存预测结果及图片；原始数据和原来的脚本均不覆盖
SUM = {SC_SUM_TRAIN,SC_SUM_TRAINH_H,SC_TEST_PARA,SC_TEST_H};
save(fullfile(output_dir,'gPC_sparse_w5_predictions.mat'),'SUM','alltest_para', ...
    'H_all','phase_index','covered','active_phases','m_list','point_counts','N','w','sparse_para_global','BoundaryL','BoundaryR');
writetable(table(m_list',phase_names',point_counts(:,1),point_counts(:,2),point_counts(:,3), ...
    'VariableNames',{'PhaseCode','Phase','Candidates','TrainPoints','TestPoints'}),fullfile(output_dir,'summary.csv'));
print(fig,fullfile(output_dir,'gPC_sparse_w5_phase_map.png'),'-dpng','-r300');
savefig(gcf,fullfile(output_dir,'gPC_sparse_w5_phase_map.fig'));
fprintf('结果保存到：%s\n',output_dir);
