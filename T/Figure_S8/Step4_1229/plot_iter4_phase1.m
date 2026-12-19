here = fileparts(mfilename('fullpath'));
previous_dir = pwd;
try
    cd(here);
    clear reproduce_training_samples smooth_sampling_background
    reproduce_training_samples('single', 4, 1);
    cd(previous_dir);
catch plot_error
    cd(previous_dir);
    rethrow(plot_error);
end
