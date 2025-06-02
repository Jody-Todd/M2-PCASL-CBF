#!/bin/bash


export FSLOUTPUTTYPE=NIFTI

topDir=$1

for caseDir in $(ls $topDir); do
	#fslmaths $topDir/$caseDir/output/baselineCBF_manmed3v.nii -nan -Tmean $topDir/$caseDir/output/mean_baselineCBF_manmed3v.nii 

	# smooth with 6mm Gaussian kernel
	fslmaths $topDir/$caseDir/output/mean_baselineCBF_manmed3v_MNI.nii.gz -s 6 -mas /usr/local/fsl/data/standard/MNI152_T1_2mm_brain_mask.nii.gz $topDir/$caseDir/output/mean_baselineCBF_manmed3v_MNI_smooth6.nii
	#fslmaths $topDir/$caseDir/output/mean_baselineCBF_med3v_MNI_smooth4.nii -mas /usr/local/fsl/data/standard/MNI152_T1_2mm_brain_mask.nii.gz $topDir/$caseDir/output/mean_baselineCBF_med3v_MNI_smooth4_masked.nii

	# smooth with 8mm Gaussian kernel
	 #fslmaths $topDir/$caseDir/output/mean_baselineCBF_med3v_MNI.nii.gz -s 8 $topDir/$caseDir/output/mean_baselineCBF_med3v_MNI_smooth8.nii
        #fslmaths $topDir/$caseDir/output/mean_baselineCBF_med3v_MNI_smooth8.nii -mas /usr/local/fsl/data/standard/MNI152_T1_2mm_brain_mask.nii.gz $topDir/$caseDir/output/mean_baselineCBF_med3v_MNI_smooth8_masked.nii



done
