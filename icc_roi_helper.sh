#!/bin/bash

# This script loops through ROIs and calls icc_roi.py
# Parameters:
#	$1: topDir

topDir=$1

for roi in $(ls $topDir/CVRTRT8P018_1543_AWP16602520240701/manmed3v_images_masked/); do
	python icc_roi.py --top_directory $topDir --path_to_roi manmed3v_images_masked/$roi
done

