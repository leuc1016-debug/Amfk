%'Squ'  'Sme'  'Tri'  'Pen'  'Hex'  'Hex8'  'D-Pen'  'Hex10'  'Dia'
%4 11 36 52 63 88 521 4110 41
%1:91:91:9

clear
clc

script_dir = fileparts(mfilename('fullpath'));
cd(script_dir);
% Shared toolboxes are stored in the archive T directory.
toolbox_root = fileparts(fileparts(script_dir));
addpath(genpath(fullfile(toolbox_root,'UQLab_Rel2.1.0')));
addpath(fullfile(toolbox_root,'dace','dace'));
uqlab;

% 鍔犺浇杈圭晫鏁版嵁
AR = load('Boundary_R').R;
AL = load('Boundary_L').L;

% 鍙傛暟璁剧疆
dchi = 0.001; ds = 0.001;
xa = 0.24; xb = 0.46; ya = 0.1; yb = 0.7;
region_bounds = [xa, xb, ya, yb];

alltest_chi = xa:dchi:xb;
alltest_f = ya:ds:yb;

% 鐢熸垚缃戞牸鍙傛暟鐐?
[techi, tef] = meshgrid(alltest_chi, alltest_f);
alltest_para = [techi(:), tef(:)];

% 杈圭晫瀹氫箟鍜屾彃鍊?
alltrain_chi = [0.24; 0.26; 0.28; 0.46];
bL = [0.125; 0.1; 0.1; 0.1];
bR = [0.55; 0.675; 0.7; 0.7];

% 閫夋嫨鍦ㄨ竟鐣屽唴鐨勬祴璇曞弬鏁?
test_chi = alltest_chi(alltest_chi >= min(alltrain_chi) & alltest_chi <= max(alltrain_chi));
L = round(interp1(alltrain_chi, bL, test_chi, 'pchip'), 4);
R = round(interp1(alltrain_chi, bR, test_chi, 'pchip'), 4);

% Updated background boundaries; retain original bounds above thresholds.
% Coordinates of interpolation nodes are [chi, f_B].
tol = 1e-10;
chi_bg = test_chi;
left_sel = chi_bg >= 0.24-tol & chi_bg < 0.26;
L(left_sel) = pchip([0.24,0.26],[0.1775,0.1],chi_bg(left_sel));
right_sel = chi_bg >= 0.24-tol & chi_bg < 0.29;
% Intentional PCHIP extrapolation for 0.275 < chi < 0.29.
R(right_sel) = pchip([0.24,0.25,0.26,0.29], ...
    [0.522,0.622,0.65625,0.7],chi_bg(right_sel));

% 鏋勫缓娴嬭瘯鍙傛暟鐭╅樀
Alltest_para = [];
for i = 1:length(test_chi)
    valid_f = alltest_f(alltest_f >= L(i)-tol & alltest_f <= R(i)+tol);
    Alltest_para = [Alltest_para; test_chi(i) * ones(length(valid_f), 1), valid_f(:)];
end

% 妯″瀷鍒楄〃
m_list = [4, 11, 36, 52, 63, 88, 521, 4110, 41];

%% 鍏ㄥ眬澶勭悊锛氱█鐤忕綉鏍煎拰gPC鍒嗘瀽
SC_SUM_TRAIN = cell(length(m_list), 1);
SC_SUM_TRAINH_H = cell(length(m_list), 1);
SC_TEST_PARA = cell(length(m_list), 1);
SC_TEST_H = cell(length(m_list), 1);
SC_TEST_uq = cell(length(m_list), 1);
SUM_TRAIN = cell(length(m_list), 1);
T=[];
for i = 1:length(m_list)
    m = m_list(i);

     filename = [num2str(i) '.mat'];

    data = load(filename, 'train');
    A_trainall = data;

    % 璁粌鏁版嵁
    train = A_trainall.train;

    % 娴嬭瘯鏁版嵁澶勭悊
    test_para = Alltest_para(Alltest_para(:,2) >= AL(m) & Alltest_para(:,2) <= AR(m), :);

    % gPC鍒嗘瀽
    train_para = train(:, 1:2);
    train_H = train(:, 3);
    model_region_bounds = [xa, xb, AL(m), AR(m)];

    t_step0 = tic;
    [test_H, Y_std] = MF_Kriging_uq2(train_para, train_H, test_para, [], model_region_bounds);
    time0 = toc(t_step0);
    T=[ T;time0]
    fprintf('Step 0 鑰楁椂: %.4f 绉抃n', time0);

    % 瀛樺偍缁撴灉
    SC_SUM_TRAIN{i,1} = train_para;
    SC_SUM_TRAINH_H{i,1} = train_H;
    SC_TEST_PARA{i,1} = test_para;
    SC_TEST_H{i,1} = test_H;
    SC_TEST_uq{i,1} = Y_std(:);
    SUM_TRAIN{i,1} = train(:, 1:3);
end

Noexist=cell(length(m_list),1);
SUM = {SC_SUM_TRAIN, SC_SUM_TRAINH_H, SC_TEST_PARA, SC_TEST_H, SC_TEST_uq,Noexist};


ht_sc_T0806
ht_T_boundary_new
set(gcf, 'WindowStyle', 'normal');
movegui(gcf, 'southwest');

%% Figure style: reproduce_training_samples.m and reference panel.
fig = gcf;
ax = gca;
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
print(fig, fullfile(script_dir, 'mainmfk_phase_diagram_newbkg.png'), '-dpng', '-r300');
