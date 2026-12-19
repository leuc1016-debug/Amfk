script_dir = fileparts(mfilename('fullpath'));
result = terr_iteration_rmse(script_dir, 'all', 1:9, Inf, 42);
