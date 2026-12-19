function main_Figure_2
%MAIN_FIGURE_2 Generate this figure's panels with one command.
% Existing numerical routines, data, plot dimensions and fonts are retained.
% Figures stay open. PNG/FIG copies are written to Result_Figure_2.
figure_dir = fileparts(mfilename('fullpath'));
previous_dir = pwd;
previous_path = path;
restore_state = onCleanup(@() restore_environment(previous_dir, previous_path)); %#ok<NASGU>
output_dir = fullfile(figure_dir, 'Result_Figure_2');
if ~isfolder(output_dir), mkdir(output_dir); end
legacy_output = fullfile(figure_dir, 'AB画图及结果0405', 'Result0405');
if ~isfolder(legacy_output), mkdir(legacy_output); end
entries = {
    fullfile(figure_dir, 'AB画图及结果0405', 'ht_phaseiter_half0406.m')
};
panel_count = 0;
for entry_index = 1:numel(entries)
    assert(isfile(entries{entry_index}), 'Missing entry file: %s', entries{entry_index});
    existing = findall(groot, 'Type', 'figure');
    run_plot_script(entries{entry_index});
    new_figures = setdiff(findall(groot, 'Type', 'figure'), existing);
    panel_count = save_panels(new_figures, output_dir, 'Figure_2', panel_count);
end
fprintf('Figure_2: %d panels saved to %s\n', panel_count, output_dir);
end

function count = save_panels(figures, output_dir, prefix, count)
% Preserve creation order and the original geometry of each figure.
if isempty(figures), return; end
numbers = arrayfun(@(fig) fig.Number, figures);
[~, order] = sort(numbers);
for index = order(:)'
    fig = figures(index);
    count = count + 1;
    stem = fullfile(output_dir, sprintf('%s_%02d', prefix, count));
    print(fig, [stem '.png'], '-dpng', '-r300');
    savefig(fig, [stem '.fig']);
end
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
