#!/bin/bash

# This script normalizes T1 images to MNI space and saves the normalized image and transformation matrix. Modified. functionality is a bit different.
#
# Parameters:
#	$1: top directory where subject data is stored
#	$2: path to T1 data relative to the subject directory
#	$3: path to anatomical-functional transformation matrix relative to subject directory
#	$4: path to functional image data relative to subject directory

topDir=$1
#anat2func_xform=$3
pathToData=$2

export FSLOUTPUTTYPE=NIFTI

for caseDir in $(ls $topDir); do
	#t1Path="$topDir/$caseDir/$2"
	#t1FileName="$(basename "${t1Path%%.nii*}")"
	#t1Dir="$(dirname $t1Path)"

	# compute transformation anatomical to MNI space
	#flirt -in $t1Path -ref /usr/local/fsl/data/standard/MNI152_T1_2mm_brain -out "$t1Dir/${t1FileName}_MNI" -omat "$t1Dir/anat2MNI.mat" -dof 12  -interp trilinear

        # concatenate anatomical-functional and anatomical-MNI transformation matricies
	#matDir="$(dirname $topDir/$caseDir/$anat2func_xform)"
	#convert_xfm -omat  "$matDir/func2anat.mat" -inverse "$topDir/$caseDir/$anat2func_xform"
	#convert_xfm -omat "$matDir/func2MNI.mat" -concat "$t1Dir/anat2MNI.mat" "$matDir/func2anat.mat"

	# apply func2MNI transform to functional image
	funcPath="$topDir/$caseDir/$pathToData"
	funcFileName="$(basename "${funcPath%%.nii*}")"
	funcDir="$(dirname $funcPath)"
	
	flirt -in $funcPath -ref /usr/local/fsl/data/standard/MNI152_T1_2mm_brain -omat "$funcDir/func2MNI.mat" -out "$funcDir/${funcFileName}_MNI" -dof 12 -interp trilinear

	echo "$caseDir done."
done
