#!/bin/bash

export FSLOUTPUTTYPE=NIFTI

################## make left and right hemisphere masks in MNI space ##################
# Input atlas in MNI space
#atlas="aal_MNI_V4.nii"

# Get x-dimension (number of voxels along x-axis)
#nx=$(fslval $atlas dim1)

# Compute midpoint
#mid=$((nx / 2))

# Left hemisphere: voxels from 0 to mid
#fslmaths $atlas -roi 0 $mid 0 -1 0 -1 0 -1 ${atlas%.nii}_L.nii

# Right hemisphere: voxels from mid to end
#fslmaths $atlas -roi $mid -1 0 -1 0 -1 0 -1 ${atlas%.nii}_R.nii
#######################################################################################

topDir=$1

for caseDir in $(ls -d $topDir/*CVRTRT8P*); do
  
  # transform masks in MNI space to subject space
  flirt -in rh_aal_mask.nii -ref "$caseDir/output/mean_baselineCBF.nii" -applyxfm -init "$caseDir/temp/MNI2func.mat" -out "$caseDir/temp/rh_func.nii" -dof 12 -interp nearestneighbour
  flirt -in lh_aal_mask.nii -ref "$caseDir/output/mean_baselineCBF.nii" -applyxfm -init "$caseDir/temp/MNI2func.mat" -out "$caseDir/temp/lh_func.nii" -dof 12 -interp nearestneighbour
  
  # mask mean_baselineCBF images
  fslmaths $caseDir/output/mean_baselineCBF.nii -mas $caseDir/temp/rh_func.nii $caseDir/output/mean_baselineCBF_rh.nii
  fslmaths $caseDir/output/mean_baselineCBF.nii -mas $caseDir/temp/lh_func.nii $caseDir/output/mean_baselineCBF_lh.nii
  
done