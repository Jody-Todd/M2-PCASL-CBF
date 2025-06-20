Scripts in this directory make up the pipeline for computing CBF images from the M2-PCASL sequence and for conducting reliability analysis from test-retest study.

The scripts in this directory use ASL Toolbox to perform motion correction on the first echo. Masking and anatomical funcitonal coregistration are accomplished using AFNI and FSL. All nifti files are saved using SPM functions as opposed to load_nii.m. The scripts in this directory are built on the demo scirpts in ~/qiu_share/neuroImagingTutorialSeries/ASL/demo/scripts.

Run any python scripts by activating jt_conda_env first.

All data processed using these scripts so far is saved in this directory or archive directory (as of 05/29/2025). 

Find ICC results for this data on Jody's PC (R projects/reproducibility_hires/)

files:
- aal_MNI_V4.nii and aal_MNI_V4.txt: AAL atlas and labels in MNI space.
- amygdala_aal_mask.nii, frontal_aal_mask.nii, hippocampus_aal_mask.nii, occipital_aal_mask.nii, parietal_aal_mask.nii, temporal_aal_mask.nii: combined ROIs from aal_MNI_V4.nii.
- csf_MNI_mask.nii, wm_MNI_mask.nii, gm_MNI_mask.nii, MNI_seg.nii: result of fast MNI_T1W_image.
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
- M2PCASL_CBF_HIRES_CL.*[0-9]: High resolution data processed with scripts from HI-RES pipeline. Linear registration requires a rough-masked mean CBF map created using Afni's 3dAutomask function. The value following CLF is the value used in this run. CLF.45 seems to create a somewhat conservative functional mask that yields pretty decent rigid body transform estimates. 
- M2PCASL_CBF_HIRES_CLF.*[0-9]_smooth3: High resolution data processed with scripts from HI-RES pipeline. In addition to modifying the clip fraction in the 3dAutomask function, the rough-masked CBF map was also smoothed using a 3mm kernel. In some cases, this resulted in a worse anatomical-functional coregistration. I am not reccomending that these maps be smoothed in addition to modifying the clip fraction. CVRTRT8P018_1543_AWP16602520240701_CLF.45_nosmooth was run with the same scripts but without smoothing (better anatomical-functional coregistration)
- M2PCASL_CBF_LOWRES_CL*: Low resolution data processed with scripts from HI-RES pipeline. Naming convention is the same as the high resolution data.
- CVRTRT8P018_1543_AWP16602520240701_CLF.45_smooth3: run of high resolution CVRTRT8P018 with smoothing the rough-masked CBF map and clip fraction in 3dAutomask of 0.45. This result gives a worse anatomical-functional coregistration compared to the run without smoothing (M2PCASL_CBF_HIRES_CLF.45_smooth3/CVRTRT8P018_1543_AWP16602520240701_CLF.45_nosmooth). 
- pld_test: testing if changing the post label delay for each slice to be the nominal post label delay removes the artifact. Banding artifact is present even when using nominal pld. 
- M2PCASL_CBF_LOWRES: low resolution data processed with CLF of 0.45 during rough brain masking. No outlier voxels removed. performs motion correction using spm_realign_asl (fwhm5 in rea flags), but uses a simple Gaussian smoothing (fwhm5) instead of ASLtemporalfiltering prior to CBF computation. 

*Note: if directory or file from this README is not found here, check archive folder.
*Note suffix _nor stands for no outliers removed (i.e. no outlier voxels removed from CBF -> see compute_cbf.m)
*Note suffix _common means that only subjects common to the lowres and hires datasets are included and outlier subjects removed.

*Note as of 06/03/2025, I am conducting analyses using data processed from M2PCASL_CBF_LOWRES_CLF.45_nor_common and M2PCASL_CBF_HIRES_CLF.45_smooth3_nor_common and the median filtered mean_baselineCBF_med3v.nii images. ROIs also derived from mean_baselineCBF_med3v.nii images. See icc_roi.xlsx on Jody's desktop. Copies of these datasets can be found in ~/ebip_share/jtodd/archive/m2pcasl_trt_final_datasets. 
*Note as of 06/20/2025, I am conducting analyses using data processed from M2PCASL_CBF_LOWRES and M2PCASL_CBF_HIRES.
