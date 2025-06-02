#!/bin/bash

# This script performs median filtering on CBF images. Ideally, the CBF maps would be computed without outlier removal. 

export FSLOUTPUTTYPE=NIFTI

topDir=$1

for caseDir in $(ls $topDir); do
	# smooth images using median filter of size 3x3x3 voxels
	echo $topDir/$caseDir
	fslmaths $topDir/$caseDir/output/baselineCBF.nii -nan -kernel boxv 3 -fmedian $topDir/$caseDir/output/baselineCBF_med5v.nii
done

