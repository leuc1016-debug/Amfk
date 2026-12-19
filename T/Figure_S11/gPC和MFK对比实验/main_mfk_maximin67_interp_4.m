%% 二维最大最小距离选点 -> 能量插值 -> 全局 MFK -> 预测相图
clear
clc

%% 1. 文件目录及工具箱
script_dir = fileparts(mfilename('fullpath'));
cd(script_dir);
% Shared toolboxes are stored in the archive T directory.
toolbox_root = fileparts(fileparts(script_dir));
addpath(genpath(fullfile(toolbox_root,'UQLab_Rel2.1.0')));
addpath(fullfile(toolbox_root,'dace','dace'));
data_dir = script_dir;       % 使用当前目录中的 Data相态编码_5.mat
output_dir = fullfile(script_dir, 'MFK_maximin67_results', datestr(now,'yyyymmdd_HHMMSS'));
uqlab;
mkdir(output_dir);

%% 2. 参数设置（全局共67个点，各相态筛选同一套点，MFK内部低保真gPC仍为二阶）
N = 2;
num_samples = 67;
xa = 0.24; xb = 0.46;
ya = 0.1;  yb = 0.7;
dchi = 0.002; df = 0.002;     % 相图预测网格间距
m_list = [4, 11, 36, 52, 63, 88, 521, 4110, 41];
phase_names = {'Squ','Sme','Tri','Pen','Hex','Hex8','D-Pen','Hex10','Dia'};
AL = load('Boundary_L.mat').L;
AR = load('Boundary_R.mat').R;

%MFK-M_LIST=11
BoundaryL=[0.46,0.1;0.442,0.1;0.402,0.1;0.36,0.1;0.31,0.1;0.252,0.1;0.24,0.124];
BoundaryR=[0.46,0.7;0.354,0.7;0.284,0.7;0.2685,0.65;0.24,0.535625];

[CHI, F] = ndgrid(xa:dchi:xb, ya:df:yb);
[train_para_global, global_candidates] = T_global_maximin67(xa,xb,ya,yb,dchi,df,num_samples);
alltest_para = [CHI(:), F(:)];  % 第一列 chi，第二列 f_B

SC_SUM_TRAIN = cell(9,1);
SC_SUM_TRAINH_H = cell(9,1);
SC_TEST_PARA = cell(9,1);
SC_TEST_H = cell(9,1);
SC_TEST_uq = cell(9,1);
H_all = inf(size(alltest_para,1),9);
active_phases = [];
point_counts = zeros(9,3);    % 全局共享点数、相态筛选后训练点数、预测点数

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

    %% Shared global points -> phase boundary filtering -> energy interpolation.
    Z = [xa, xb, AL(m), AR(m)];
    boundary_valid = train_para_global(:,1)>=Z(1) & train_para_global(:,1)<=Z(2) & ...
        train_para_global(:,2)>=Z(3) & train_para_global(:,2)<=Z(4);
    selected_global_indices = find(boundary_valid);
    train_para = train_para_global(boundary_valid,:);
    energy_interp = scatteredInterpolant(data_para(:,1),data_para(:,2),data_H,'natural','none');
    train_H = energy_interp(train_para(:,1),train_para(:,2));
    nearest_filled_idx = find(isnan(train_H));
    if ~isempty(nearest_filled_idx)
        F_nearest = scatteredInterpolant(data_para(:,1),data_para(:,2),data_H,'nearest','nearest');
        train_H(nearest_filled_idx) = F_nearest(train_para(nearest_filled_idx,1),train_para(nearest_filled_idx,2));
    end
    assert(all(isfinite(train_H)),'Nonfinite training energy.');
    % Saved compatibility fields now refer to the shared global design.
    candidate_para = train_para_global;
    candidate_H = energy_interp(candidate_para(:,1),candidate_para(:,2));
    selected = selected_global_indices;
    assert(isequal(train_para,train_para_global(selected,:)));
    A = [ones(size(train_H)),train_para,train_para.^2,prod(train_para,2)];
    assert(size(train_para,1)>=6 && rank(A)==6,'相态%d的有效点不足以构造二阶gPC',i);

    %% 6. MFK prediction; phase 11 uses the prescribed PCHIP test boundaries.
    if m == 11
        % Prescribed phase-11 test boundaries (columns: chi, f).
        boundary_left = sortrows(BoundaryL,1);
        boundary_right = sortrows(BoundaryR,1);
        left_f = interp1(boundary_left(:,1),boundary_left(:,2),alltest_para(:,1),'pchip','extrap');
        right_f = interp1(boundary_right(:,1),boundary_right(:,2),alltest_para(:,1),'pchip','extrap');
        mask = alltest_para(:,2)>=max(ya,left_f) & ...
            alltest_para(:,2)<=min(yb,right_f);
    else
        mask = alltest_para(:,2)>=Z(3) & alltest_para(:,2)<=Z(4);
        mask = mask & isfinite(energy_interp(alltest_para(:,1),alltest_para(:,2)));
    end
    test_para = alltest_para(mask,:);
    [test_H,Y_std] = MF_Kriging_uq2(train_para,train_H,test_para,[],Z);
    assert(all(isfinite(test_H)),'预测值出现非有限数');
    SC_SUM_TRAIN{i} = train_para;
    SC_SUM_TRAINH_H{i} = train_H;
    SC_TEST_PARA{i} = test_para;
    SC_TEST_H{i} = test_H;
    SC_TEST_uq{i} = Y_std(:);
    H_all(mask,i) = test_H;
    active_phases(end+1) = i;
    point_counts(i,:) = [size(candidate_para,1),size(train_para,1),size(test_para,1)];
    save(fullfile(output_dir,sprintf('phase%d_training.mat',i)), ...
        'candidate_para','candidate_H','selected','train_para','train_H','Z','filename', ...
        'train_para_global','selected_global_indices','nearest_filled_idx');
    fprintf('%s：%d个全局共享点，%d个maximin训练点。\n',phase_names{i},size(candidate_para,1),size(train_para,1));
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
SUM = {SC_SUM_TRAIN,SC_SUM_TRAINH_H,SC_TEST_PARA,SC_TEST_H,SC_TEST_uq};
save(fullfile(output_dir,'MFK_maximin67_predictions.mat'),'SUM','alltest_para', ...
    'H_all','phase_index','covered','active_phases','m_list','point_counts','N','num_samples','train_para_global','global_candidates','BoundaryL','BoundaryR');
writetable(table(m_list',phase_names',point_counts(:,1),point_counts(:,2),point_counts(:,3), ...
    'VariableNames',{'PhaseCode','Phase','Candidates','TrainPoints','TestPoints'}),fullfile(output_dir,'summary.csv'));
print(fig,fullfile(output_dir,'MFK_maximin67_phase_map.png'),'-dpng','-r300');
savefig(gcf,fullfile(output_dir,'MFK_maximin67_phase_map.fig'));
fprintf('结果保存到：%s\n',output_dir);
