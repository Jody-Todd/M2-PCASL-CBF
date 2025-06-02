function calc_baseline(subj_path) %, motionpath)

env=environment_config();

% TR = 4.064

nii_info = niftiinfo([subj_path, filesep, 'temp', filesep, 'echo1.nii']);
TR = nii_info.PixelDimensions(4);

startvol = 5;
% baselinenum should be smallest value such that floor((startvol + baselinenum)*TR) = 120
baselinenum = 1;  
while floor((startvol + baselinenum)*TR) < 120
  baselinenum = baselinenum + 1;
end

cbf_vol = spm_vol([subj_path, filesep, 'output', filesep, 'cbf_masked.nii']);
cbfImgs = spm_read_vols(cbf_vol);
mean_cbfbaseline = mean(cbfImgs(:,:,:,startvol:startvol+baselinenum-1),4); % mean baseline
cbfbaseline = cbfImgs(:,:,:,startvol:startvol+baselinenum-1); % baseline timeseries

baseVol = cbf_vol(1);
baseVol.fname = [subj_path, filesep, 'output', filesep, 'mean_baselineCBF.nii'];
spm_write_vol(baseVol, mean_cbfbaseline); 


% Write each time point (3D volume) to the NIfTI file
V = cbf_vol(1);
V.fname = [subj_path, filesep, 'output', filesep, 'baselineCBF.nii'];
V.dim = size(cbfbaseline(:, :, :, 1));  % Set the dimensions of the 3D volume (spatial dims)
V = spm_create_vol(V); % Initialize the NIfTI file header using spm_create_vol

for t = 1:size(cbfbaseline, 4)
    V.n = [t, 1];  % Update the header to indicate the time point
    spm_write_vol(V, cbfbaseline(:, :, :, t));  % Write the 3D volume for time point t
end


motion_file = dir(fullfile(subj_path, 'temp', 'rp_*.txt'));
motion = load(fullfile(subj_path, 'temp', motion_file(1).name));
baseline_motion = motion(startvol-1:startvol+baselinenum, :);
dlmwrite([subj_path, filesep, 'temp', filesep, 'baseline_motion.txt'], baseline_motion, 'precision', '%.4f', 'delimiter', '\t');

end

