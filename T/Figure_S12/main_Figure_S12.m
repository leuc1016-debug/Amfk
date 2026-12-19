function main_Figure_S12
%MAIN_FIGURE_S12 Generate all three Figure S12 panels from saved MAT data.
% Run this file without arguments. The three figures remain open, and PNG/FIG
% files are saved in Result_S12 beside this entry file.

s12_root = fileparts(mfilename('fullpath'));
s12_code_dir = fullfile(s12_root, 'AMFK_end');
s12_required = {'local_T_subend.m', 'ht_T_phase_Smooth.m', ...
    'ht_T_boundary_new.m', 'TSUM0912_4.mat', 'SUM1127_97.mat', 'SUM1116.mat'};
for s12_index_required = 1:numel(s12_required)
    s12_required_path = fullfile(s12_code_dir, s12_required{s12_index_required});
    assert(isfile(s12_required_path), 'FigureS12:MissingFile', ...
        'Required file is missing: %s', s12_required_path);
end

% Use the matching local scripts and restore the caller's directory on exit.
s12_previous_dir = pwd;
s12_restore_dir = onCleanup(@() cd(s12_previous_dir)); %#ok<NASGU>
cd(s12_code_dir);

% The existing entry draws panel (a), then calls the plotter for (b) and (c).
run(fullfile(s12_code_dir, 'local_T_subend.m'));
fprintf('All three Figure S12 panels are ready: %s\n', ...
    fullfile(s12_root, 'Result_S12'));
end
