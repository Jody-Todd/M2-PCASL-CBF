Scripts in this directory make up the pipeline for computing CBF images from the M2-PCASL sequence and for conducting reliability analysis from test-retest study.

The scripts in this directory use ASL Toolbox to perform motion correction on the first echo. Masking and anatomical funcitonal coregistration are accomplished using AFNI and FSL. All nifti files are saved using SPM functions as opposed to load_nii.m. The scripts in this directory are built on the demo scirpts in ~/qiu_share/neuroImagingTutorialSeries/ASL/demo/scripts.

Run any python scripts by activating jt_conda_env first.

All data processed using these scripts so far is saved in this directory or archive directory (as of 05/29/2025). 

Find ICC results for this data on Jody's PC (R projects/reproducibility_hires/)

files:
- aal_MNI_V4.nii and aal_MNI_V4.txt: AAL atlas and labels in MNI space.
- amygdala_aal_mask.nii, frontal_aal_mask.nii, hippocampus_aal_mask.nii, occipital_aal_mask.nii, parietal_aal_mask.nii, temporal_aal_mask.nii: combined ROIs from aal_MNI_V4.nii.
- csf_MNI_mask.nii, wm_MNI_mask.nii, gm_MNI_mask.nii, MNI_seg.nii: result of fast usr/local/fsl/data/standard/MNI152_T1_2mm_brain.nii.gz
- CVRTRT8P_CVR_subjects.txt: text file containing M2PCASL CVR (lowres) data to be fed to qsub scripts.
- CVRTRT8P_subjects.txt: text file containing all the high resolution M2PCASL acquisitions (all subjects) to be fed to qsub scripts.
- compute_SD.sh: this script computes the standard deviation of a 4D timeseries from data found in top_directory/subj/path_to_data
- icc_roi.txt: output of icc_roi.py if write_file==True.

scripts:
- icc_map.py
    # This function computes the voxelwise ICC map for all images found in top_directory/subject_directory/path_to_data and saves the map in
    # nifti format.
    #
    # Parameters:
    #   top_directory: top directory where all subject data is stored
    #   path_to_data: path relative to top_directory/subject_directory to image data
    #
    # Returns:
    #   ICC: ICC map as a 3D numpy array.
- icc_roi.py:
    # BEFORE RUNNING CODE, CHANGE VALUE OF write_file.
    #
    # compute ICC for a given roi using the pg.intraclass_corr function.
    #
    # Parameters:
    #   top_directory: top directory where all subject data is stored
    #   path_to_roi: path to roi relative to top_directory/subject_directory
    #
    # Returns:
    #   None
    # 
    # Outputs a icc text file if write_file==True.
- aal_roi.sh:  This script aligns the MNI brain to functional image space then uses this transform to register the AAL atlas to the funcitonal image. Masks are created from the atlas and the functional image is masked. The output files can be found in $caseDir/images_masked and $caseDir/masks.
- icc_roi_helper.sh: This script loops through available ROIs generated from aal_roi.sh and calls icc_roi.py on each of them.
- iccmap_roi.sh: This script takes as input the ICC map generated from icc_map.py and computes the average voxelwise ICC within a region of interest defined by the AAL masks found in this directory.
- median_filter.sh: performs median filtering using fslmaths on baselineCBF nifti images using a 3x3x3 voxel kernel.
- mni_norm.sh: This script normalizes T1 images to MNI space and saves the normalized image and transformation matrix.
- plotICCmap.m: QC for ICC map generated from icc_map.py. Generates a figure of slices from the ICC map and a histogram of the ICC map. Script should be modified to save these 2 figures with the filename you want. 
- zero_csf.sh: creates GM+WM masks to remove signal coming from CSF.

Directories:
- archive: processing scripts and data used during pipeline development.
- M2PCASL_CBF_LOWRES: low resolution data processed with CLF of 0.45 during rough brain masking. No outlier voxels removed. performs motion correction using spm_realign_asl (fwhm5 in rea flags), but uses a simple Gaussian smoothing (fwhm5) instead of ASLtemporalfiltering prior to CBF computation. 
- M2PCASL_CBF_LOWRES_NONE: low resolution data processed with CLF of 0.45 during rough brain masking. No outlier voxels removed. performs motion correction using spm_realign_asl (fwhm3 in rea flags), but no Gaussian smoothing and no ASLtemporalfiltering prior to CBF computation. 
- M2PCASL_CBF_LOWRES_FWHM3: low resolution data processed with CLF of 0.45 during rough brain masking. No outlier voxels removed. performs motion correction using spm_realign_asl (fwhm3 in rea flags), but uses a simple Gaussian smoothing (fwhm3) instead of ASLtemporalfiltering prior to CBF computation. 
- M2PCASL_CBF_LOWRES_FWHM3: low resolution data processed with CLF of 0.45 during rough brain masking. No outlier voxels removed. performs motion correction using spm_realign_asl (fwhm3 in rea flags), but uses a simple Gaussian smoothing (fwhm5) instead of ASLtemporalfiltering prior to CBF computation.
- M2PCASL_CBF_HIRES: high resolution data processed with CLF of 0.45 during rough brain masking. No outlier voxels removed. performs motion correction using spm_realign_asl (fwhm5 in rea flags), but uses a simple Gaussian smoothing (fwhm5) instead of ASLtemporalfiltering prior to CBF computation. 
- M2PCASL_CBF_HIRES_NONE: high resolution data processed with CLF of 0.45 during rough brain masking. No outlier voxels removed. performs motion correction using spm_realign_asl (fwhm3 in rea flags), but no Gaussian smoothing and no ASLtemporalfiltering prior to CBF computation. 
- M2PCASL_CBF_HIRES_FWHM3: high resolution data processed with CLF of 0.45 during rough brain masking. No outlier voxels removed. performs motion correction using spm_realign_asl (fwhm3 in rea flags), but uses a simple Gaussian smoothing (fwhm3) instead of ASLtemporalfiltering prior to CBF computation. 
- M2PCASL_CBF_HIRES_FWHM5: high resolution data processed with CLF of 0.45 during rough brain masking. No outlier voxels removed. performs motion correction using spm_realign_asl (fwhm3 in rea flags), but uses a simple Gaussian smoothing (fwhm5) instead of ASLtemporalfiltering prior to CBF computation. 

*Note: if directory or file from this README is not found here, check archive folder.
*Note as of 06/20/2025, I am conducting analyses using data processed from M2PCASL_CBF_LOWRES and M2PCASL_CBF_HIRES.
*Note as of 11/18/2025, I am conducting analyses using data processed from M2PCASL_CBF_LOWRES_NONE, M2PCASL_CBF_LOWRES_FWHM3, M2PCASL_CBF_LOWRES_FWHM5, M2PCASL_CBF_HIRES_NONE, M2PCASL_CBF_HIRES_FWHM3, M2PCASL_CBF_HIRES_FWHM5. ROI reliability results can be found in 
  icc_roi_mean_baselineCBF_fwhm3_hires.txt
  icc_roi_mean_baselineCBF_fwhm3_lowres.txt
  icc_roi_mean_baselineCBF_fwhm5_hires.txt
  icc_roi_mean_baselineCBF_fwhm5_lowres.txt
  icc_roi_mean_baselineCBF_none_hires.txt
  icc_roi_mean_baselineCBF_none_lowres.txt
  
