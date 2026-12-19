clear
clc
%close all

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
alltest_para(:, 1) = reshape(techi, [], 1);
alltest_para(:, 2) = reshape(tef, [], 1);

% alltrain_chi = [0.4; 0.25; 0.15; 0.12; 0.105];
% findL = [0.125; 0.16875; 0.275; 0.375; 0.475];
%alltrain_chi = [0.100000000000000, 0.120829553260892,0.148603979617667, 0.250000000000000, 0.336602540378444, 0.400000000000000];
%findL   = [0.391167594332495,0.357735026918963, 0.300000000000000, 0.164805306156889, 0.136426701916446, 0.136426701916446];

% alltrain_chi=[0.4,0.35,0.3,0.25,0.2,0.15,0.1];
% findL=[0.1125,0.1375,0.1375,0.164805306156889,0.2125,0.2875,0.4];

%alltrain_chi=[0.4,0.3859269768908,0.379170446739108,0.366189500386223,0.336602540378444,0.330770396515852,0.300997156537728,0.25,0.199002843462272,0.169229603484148,0.163397459621556,0.133810499613778,0.120829553260892,0.1140730231092,0.1];
%findL=[0.1125,0.1125,0.110566243270259,0.133810499613778,0.136426701916446,0.1375,0.152831216351297,0.164805306156889,0.198963702891816,0.2375,0.249002843462272,0.314433756729741,0.343301270189222,0.3875,0.5];


alltrain_chi=[0.4,0.3859269768908,0.366189500386223,0.330770396515852,...
     0.25,0.169229603484148,0.133810499613778,0.1140730231092,0.1];

findL=[0.11,0.1125,0.133810499613778,0.1375,...
   0.164805306156889,0.2375,0.314433756729741,0.3875,0.5];


alltrain_chi=[0.4,0.379170446739108,0.336602540378444,0.300997156537728,...
     0.199002843462272,0.163397459621556,0.120829553260892,0.1];

findL=[0.11,0.110566243270259,0.136426701916446,0.152831216351297,...
   0.198963702891816,0.249002843462272,0.343301270189222,0.5];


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
boundary_data = load('exist_noexist_boundary.mat', 'EXIST_BOUNDARY');

sparse_data = load('sparsepoint.mat');
if ~isfield(sparse_data, 'uu')
    error('sparsepoint.mat must contain variable uu.');
end
sparse_para = sparse_data.uu';
sparse_para = unique(round(sparse_para, 12), 'rows', 'stable');

Z = [
    min([Alltest_para(:, 1); sparse_para(:, 1)]), max([Alltest_para(:, 1); sparse_para(:, 1)]), ...
    min([Alltest_para(:, 2); sparse_para(:, 2)]), max([Alltest_para(:, 2); sparse_para(:, 2)])
];

SC_SUM_TRAIN = cell(5, 1);
SC_SUM_TRAINH_H = cell(5, 1);
SC_TEST_PARA = cell(5, 1);
SC_TEST_H_gPC = cell(5, 1);
SC_TEST_uq_gPC = cell(5, 1);
SC_TEST_H_MFK = cell(5, 1);
SC_TEST_uq_MFK = cell(5, 1);
SUM_TRAIN_SPARSEPOINT = cell(5, 1);
INTERP_INFO = cell(5, 1);
VALID_SPARSE_PARA = cell(5, 1);

for m = [1:3, 5]
    test_para = Alltest_para;
    boundary_info = boundary_data.EXIST_BOUNDARY{m, 1};

    train_para = sparse_para(is_valid_by_boundary(sparse_para, boundary_info, m), :);
    train_para = unique(train_para, 'rows', 'stable');
    [train_H, interp_info] = interpolate_energy_on_sparsepoint(m, train_para);

    test_H_gPC = gPC_le(train_para, train_H, Z, test_para);
    [test_H_MFK, Y_std_MFK] = MF_Kriging_uq2(train_para, train_H, test_para, [], Z);

    SC_SUM_TRAIN{m, 1} = train_para;
    SC_SUM_TRAINH_H{m, 1} = train_H;
    SC_TEST_PARA{m, 1} = test_para;
    SC_TEST_H_gPC{m, 1} = test_H_gPC;
    SC_TEST_uq_gPC{m, 1} = ones(length(test_H_gPC), 1);
    SC_TEST_H_MFK{m, 1} = test_H_MFK;
    SC_TEST_uq_MFK{m, 1} = Y_std_MFK;
    SUM_TRAIN_SPARSEPOINT{m, 1} = [train_para, train_H, m * ones(size(train_para, 1), 1)];
    INTERP_INFO{m, 1} = interp_info;
    VALID_SPARSE_PARA{m, 1} = train_para;

    fprintf('Data%d: valid sparse training points = %d / %d, nearest-filled points = %d\n', ...
        m, size(train_para, 1), size(sparse_para, 1), interp_info.NumNearestFilled);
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
title(gca, ''); % Keep the fixed axes layout and font sizes below.
xlim([0.1,0.5])
ax = gca;
ax.Layer = 'top';
xticks(ax,[0.2 0.3 0.4 0.5])
box on
set(gca,'LineWidth',2.5)
set(gca,'TickDir','none')
%axis off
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
print(figure5_handle, fullfile(run_folder, 'gPC_sparse.png'), '-dpng', '-r250');
hold off

% Diagnostic plot omitted; retain only the corresponding Figure 5 panel.

% figure % ht_sc_AB3 creates the result figure.
% SC_TEST_H = SC_TEST_H_MFK;
% SC_TEST_uq = SC_TEST_uq_MFK;
% ht_sc_AB3
% hold on
% ht_boundary
% title('MFK')
%saveas(gcf, fullfile(run_folder, sprintf('MFK_sparse.png')));
% hold off



function valid = is_valid_by_boundary(points, boundary_info, phase_label)
    left = interp1(boundary_info.InterpolatedBoundary(:, 1), ...
        boundary_info.InterpolatedBoundary(:, 2), points(:, 1), 'linear', 'extrap');

    if phase_label == 3
        right = interp1(boundary_info.RightBoundaryInterpolated(:, 1), ...
            boundary_info.RightBoundaryInterpolated(:, 2), points(:, 1), 'linear', 'extrap');
    else
        right = 0.5 * ones(size(points, 1), 1);
    end

    valid = points(:, 2) >= max(0.1, left) & points(:, 2) <= min(0.5, right);
end

function [train_H, interp_info] = interpolate_energy_on_sparsepoint(phase_label, train_para)
    data_file = ['train_interp_Data' num2str(phase_label) '.mat'];
    if ~exist(data_file, 'file')
        error('Cannot find %s. Please run train_interpart.m first.', data_file);
    end

    loaded = load(data_file, 'train_interp');
    source_data = loaded.train_interp;
    source_para = source_data(:, 1:2);
    source_H = source_data(:, 3);

    F_natural = scatteredInterpolant(source_para(:, 1), source_para(:, 2), source_H, 'natural', 'none');
    train_H = F_natural(train_para(:, 1), train_para(:, 2));

    nearest_filled_idx = find(isnan(train_H));
    if ~isempty(nearest_filled_idx)
        F_nearest = scatteredInterpolant(source_para(:, 1), source_para(:, 2), source_H, 'nearest', 'nearest');
        train_H(nearest_filled_idx) = F_nearest( ...
            train_para(nearest_filled_idx, 1), train_para(nearest_filled_idx, 2));
    end

    interp_info = struct();
    interp_info.DataFile = data_file;
    interp_info.NumSparsePoints = size(train_para, 1);
    interp_info.NumNearestFilled = numel(nearest_filled_idx);
    interp_info.NearestFilledIndex = nearest_filled_idx;
    interp_info.NearestFilledPoints = train_para(nearest_filled_idx, :);
end



