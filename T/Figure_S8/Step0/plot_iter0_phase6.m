here = fileparts(mfilename('fullpath'));
addpath(here);
for phase=1:9
reproduce_training_samples('single', 0, phase);
end
