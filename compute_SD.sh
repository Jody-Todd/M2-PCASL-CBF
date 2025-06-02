#!/bin/bash

# this script computes the standard deviation of a 4D timeseries from data found in top_directory/subj/path_to_data


# Parameters:
#	$1: absolute path to top directory
#	$2: path to data relative to individual subject directory
# 

export FSLOUTPUTTYPE=NIFTI

topDir="$1"
pathToData="$2"
filename=$(basename "${pathToData%.*}")
parentDir=$(dirname "$pathToData")
if [ $parentDir == "." ]; then parentDir=""; fi

# Iterate over each directory in topDir
for caseDir in "$topDir"/*; do
    if [ -d "$caseDir" ]; then
        dataPath="$caseDir/$pathToData"
         
        # Compute the mean, std, and tSNR images
        fslmaths "$dataPath" -Tstd "$caseDir/${parentDir:+$parentDir/}${filename}_std.nii"
        
        echo "$(basename $caseDir) Done"
    fi
done

