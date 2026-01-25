function make_ICC_aal(icc_roi_txt_file, out_fname)
% this function creates an atlas where the lookup values are ICC values
%
% icc_roi_txt_file: text file of ROIs and there corresponding ICCs. Expects
%   columns "ROI" and "ICC". icc_roi.py can create this file.
%
% out_fname: output file name of the nifti file where the icc values will
%   be mapped.

addpath('/home/jtodd47/ebip_share/jtodd/matlab/spm12');

% Load atlas
V = spm_vol('aal_MNI_V4.nii'); 
atlas = spm_read_vols(V);

% Load ICCs from text file
icc_tab = readtable(icc_roi_txt_file);
icc_dict = dictionary(string(icc_tab.ROI), icc_tab.ICC);

% Load atlas labels
label_tab = readtable('aal_MNI_V4.txt');
label_dict = dictionary(string(label_tab.Var2), label_tab.Var1);

% Initialize output volume
ICCmap = zeros(size(atlas));

% Loop through atlas labels
rois = keys(label_dict);
for i = 1:length(rois)
    
    roi = rois(i); % current roi (e.g. 'Precentral_L')
    roi_idx = label_dict(roi);

    if contains(roi, 'Cerebelum')
        icc = 0; % don't include cerebelum
    elseif isKey(icc_dict, roi)
        icc = icc_dict(roi); % icc value for current roi
        if isnan(icc)
            icc = 0; % set nans to 0
        end
    else 
        icc = 0; % if roi not found in icc_dict, set icc to 0
    end

    mask = (atlas == roi_idx);
    ICCmap(mask) = icc;
end

% Save new NIfTI
Vout = V;
Vout.dt = [16 0];
Vout.fname = out_fname;
spm_write_vol(Vout, ICCmap);

end