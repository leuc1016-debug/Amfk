function results = main_AB_Indicator
%MAIN_AB_INDICATOR Calculate all archived iteration-change rates.
here = fileparts(mfilename('fullpath'));
previous_dir = pwd;
restore_dir = onCleanup(@() cd(previous_dir)); %#ok<NASGU>
cd(here);
run(fullfile(here, 'main_comerr.m'));
output_dir = fullfile(here, 'Result_Indicator');
if ~isfolder(output_dir), mkdir(output_dir); end
writetable(results, fullfile(output_dir, 'change_rates.csv'));
save(fullfile(output_dir, 'change_rates.mat'), 'results');
disp(results);
fprintf('Change rates saved to %s\n', output_dir);
end
