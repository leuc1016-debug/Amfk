% Plot all nine phases at iteration 3, including phases with no new samples.
here = fileparts(mfilename('fullpath'));
addpath(here);
previous_dir = pwd;
try
    cd(here);
    clear reproduce_training_samples smooth_sampling_background
    for phase = [1:7,9]
        reproduce_training_samples('single', 3, phase);
    end
    cd(previous_dir);
catch plot_error
    cd(previous_dir);
    rethrow(plot_error);
end
