function main_Figure_S5
%MAIN_FIGURE_S5 Generate this figure's panels with one command.
% Existing numerical routines, data, plot dimensions and fonts are retained.
% Figures stay open. PNG/FIG copies are written to Result_Figure_S5.
figure_dir = fileparts(mfilename('fullpath'));
previous_dir = pwd;
previous_path = path;
restore_state = onCleanup(@() restore_environment(previous_dir, previous_path)); %#ok<NASGU>
output_dir = fullfile(figure_dir, 'Result_Figure_S5');
if ~isfolder(output_dir), mkdir(output_dir); end
code_dir = fullfile(figure_dir, 'AB画图及结果0405');
cd(code_dir);
addpath(code_dir, '-begin');
local_ABERR_fourphase_random_test(code_dir, output_dir);
% This existing routine closes its figures after saving; reopen the results.
saved = dir(fullfile(output_dir, 'phase1235_N*_group*.fig'));
for index = 1:numel(saved)
    openfig(fullfile(saved(index).folder, saved(index).name), 'new', 'visible');
end
fprintf('Figure_S5: %d panels saved to %s\n', numel(saved), output_dir);
end

function run_plot_script(entry_file)
% Keep each script's variables and clear commands out of the main workspace.
entry_dir = fileparts(entry_file);
cd(entry_dir);
addpath(entry_dir, '-begin');
clear reproduce_training_samples smooth_sampling_background
run(entry_file);
end

function restore_environment(previous_dir, previous_path)
cd(previous_dir);
path(previous_path);
end
