%clear
%clc
close all

script_dir = fileparts(mfilename('fullpath'));
cd(script_dir);

uqlab_candidates = {
    fullfile(script_dir, 'UQLab_Rel2.1.0')
    fullfile(fileparts(fileparts(script_dir)), 'UQLab_Rel2.1.0')
};

uqlab_path = '';
for i = 1:numel(uqlab_candidates)
    if exist(uqlab_candidates{i}, 'dir')
        uqlab_path = uqlab_candidates{i};
        break
    end
end

if isempty(uqlab_path)
    error('Cannot find UQLab_Rel2.1.0. Please add the UQLab path before running this script.');
end

addpath(genpath(uqlab_path));
addpath(fullfile(script_dir, 'dace', 'dace'));
uqlab;

dchi = 0.002;
ds = 0.002;
alltest_chi = [0.1, 0.102, 0.104, 0.105, 0.106:dchi:0.40];
alltest_f = 0.1:ds:0.5;
[techi, tef] = meshgrid(alltest_chi, alltest_f);
% Rebuild the entire grid to avoid dimensions left by previous scripts.
alltest_para = [techi(:), tef(:)];

xa = 0.1;
xb = 0.4;
ya = 0.1;
yb = 0.5;
Z = [xa, xb, ya, yb];

alltrain_chi = [0.4; 0.25; 0.15; 0.12; 0.105];
findL = [0.125; 0.16875; 0.275; 0.375; 0.475];
findR = 1 - findL;
bL = findL;
bR = findR;

test_chi = alltest_chi(find(alltest_chi <= max(alltrain_chi) & alltest_chi >= min(alltrain_chi)));
L = interp1(alltrain_chi, bL, test_chi, 'pchip');
R = interp1(alltrain_chi, bR, test_chi, 'pchip');

test_para = [];
alltest_f = round(alltest_f, 4);
R = round(R, 4);
L = round(L, 4);
for ik = 1:length(test_chi)
    test_f = (alltest_f(find(alltest_f <= R(ik) & alltest_f >= L(ik))))';
    test_para = [test_para; test_chi(ik) * ones(length(test_f), 1), test_f];
end
Alltest_para = test_para;

rng(1);
num_train_target = 189;

SC_SUM_TRAIN = cell(5, 1);
SC_SUM_TRAINH_H = cell(5, 1);
SC_TEST_PARA = cell(5, 1);
SC_TEST_H_gPC = cell(5, 1);
SC_TEST_uq_gPC = cell(5, 1);
SC_TEST_H_MFK = cell(5, 1);
SC_TEST_uq_MFK = cell(5, 1);
SUM_TRAIN_COMMON = cell(5, 1);
boundary_data = load('exist_noexist_boundary.mat', 'EXIST_BOUNDARY');

for m = [1:3, 5]
    boundary_info = boundary_data.EXIST_BOUNDARY{m, 1};
    if i==3
    Alltest_para = Alltest_para(is_valid_by_boundary(Alltest_para, boundary_info, m), :);
    end
    test_para = Alltest_para;
    %name = ['newSUM_DATA_' num2str(m)];
    %sname = 'Data';
    name = ['Train' num2str(m)];
    sname = ['Train' num2str(m)];
    pre = load(name);
    A_trainall = pre.(sname);

    [~, ia] = unique(A_trainall(:, 1:2), 'rows', 'stable');
    A_trainall = A_trainall(ia, :);

    num_train = min(num_train_target, size(A_trainall, 1));
    train_idx = randperm(size(A_trainall, 1), num_train);
    train = A_trainall(train_idx, :);

    train_para = train(:, 1:2);
    train_H = train(:, 3);

    test_H_gPC = gPC_le(train_para, train_H, Z, test_para);
    [test_H_MFK, Y_std_MFK] = MF_Kriging_uq2(train_para, train_H, test_para, [], Z);

    SC_SUM_TRAIN{m, 1} = train_para;
    SC_SUM_TRAINH_H{m, 1} = train_H;
    SC_TEST_PARA{m, 1} = test_para;
    SC_TEST_H_gPC{m, 1} = test_H_gPC;
    SC_TEST_uq_gPC{m, 1} = ones(length(test_H_gPC), 1);
    SC_TEST_H_MFK{m, 1} = test_H_MFK;
    SC_TEST_uq_MFK{m, 1} = Y_std_MFK;
    SUM_TRAIN_COMMON{m, 1} = [train, m * ones(size(train, 1), 1)];
end

SUM_gPC{1, 1} = SC_SUM_TRAIN;
SUM_gPC{1, 2} = SC_SUM_TRAINH_H;
SUM_gPC{1, 3} = SC_TEST_PARA;
SUM_gPC{1, 4} = SC_TEST_H_gPC;
SUM_gPC{1, 5} = SC_TEST_uq_gPC;

SUM_MFK{1, 1} = SC_SUM_TRAIN;
SUM_MFK{1, 2} = SC_SUM_TRAINH_H;
SUM_MFK{1, 3} = SC_TEST_PARA;
SUM_MFK{1, 4} = SC_TEST_H_MFK;
SUM_MFK{1, 5} = SC_TEST_uq_MFK;

 run_folder = sprintf('trainsetgPCMFk');
    if ~exist(run_folder, 'dir')
        mkdir(run_folder);
    end

% figure % ht_sc_AB3 creates the result figure.
SC_TEST_H = SC_TEST_H_gPC;
SC_TEST_uq = SC_TEST_uq_gPC;
ht_sc_AB3
hold on
ht_boundary
xlim([0.1,0.5])
ax = gca;
ax.Layer = 'top';
xticks(ax,[0.2 0.3 0.4 0.5])
box on
set(gca,'LineWidth',2.5)
set(gca,'TickDir','none')
title(gca, ''); % gPC: keep the fixed axes layout and font sizes below.

% Fixed export canvas: same 1449 x 1085 pixels as each Figure 5 SVG panel.
% Keep these settings identical in the four result-plot blocks.
figure5_handle = gcf;
set(figure5_handle, 'Units', 'pixels', 'Position', [100 100 560 420]);
% Lock the axes rectangle to match the original SVG panel (about 1.50:1).
% Prevent panels without titles from automatically becoming taller.
figure5_axes = gca;
set(figure5_axes, 'Units', 'normalized', ...
    'PositionConstraint', 'innerposition', ...
    'Position', [237/1449 240/1085 1075/1449 714/1085]);
set(figure5_handle, 'PaperUnits', 'inches', ...
    'PaperPosition', [0 0 1449/250 1085/250], ...
    'PaperSize', [1449/250 1085/250], 'PaperPositionMode', 'manual');
print(figure5_handle, fullfile(run_folder, 'gPC_train.png'), '-dpng', '-r250');
hold off

% figure % ht_sc_AB3 creates the result figure.
SC_TEST_H = SC_TEST_H_MFK;
SC_TEST_uq = SC_TEST_uq_MFK;
ht_sc_AB3
hold on
ht_boundary
xlim([0.1,0.5])
ax = gca;
ax.Layer = 'top';
xticks(ax,[0.2 0.3 0.4 0.5])
title(gca, ''); % MFK: keep the fixed axes layout and font sizes below.
box on
set(gca,'LineWidth',2.5)
set(gca,'TickDir','none')
% Fixed export canvas: same 1449 x 1085 pixels as each Figure 5 SVG panel.
% Keep these settings identical in the four result-plot blocks.
figure5_handle = gcf;
set(figure5_handle, 'Units', 'pixels', 'Position', [100 100 560 420]);
% Lock the axes rectangle to match the original SVG panel (about 1.50:1).
% Prevent panels without titles from automatically becoming taller.
figure5_axes = gca;
set(figure5_axes, 'Units', 'normalized', ...
    'PositionConstraint', 'innerposition', ...
    'Position', [237/1449 240/1085 1075/1449 714/1085]);
set(figure5_handle, 'PaperUnits', 'inches', ...
    'PaperPosition', [0 0 1449/250 1085/250], ...
    'PaperSize', [1449/250 1085/250], 'PaperPositionMode', 'manual');
print(figure5_handle, fullfile(run_folder, 'MFK_train.png'), '-dpng', '-r250');
hold off


