#!/bin/bash

# This script loops through ROIs and calls icc_roi.py
# Parameters:
#	$1: topDir

topDir=$1

for roi in $(ls $topDir/CVRTRT8P018_1543_AWP16602520240701/output/mean_baselineCBF_images_masked/); do
	python icc_roi.py --top_directory $topDir --path_to_roi output/mean_baselineCBF_images_masked/$roi
done

