#!/usr/bin/env python

# run conda activate jt_conda_env first

import numpy as np
import pandas as pd
import os
import nibabel as nib
from collections import Counter
import sys
import matplotlib.pyplot as plt
import argparse
from argparse import RawTextHelpFormatter



def computeAvg(top_directory, path_to_data):
    # This function computes the average of all 3D volumes found in top_directory/subject_directory/path_to_data and saves the map in nifti format.
    #
    # Parameters:
    #   top_directory: top directory where all subject data is stored
    #   path_to_data: path relative to top_directory/subject_directory to image data
    #
    # Returns:
    #   None
    
    print("Computing Average Volume")

    subj_dirs = [d for d in os.listdir(top_directory) if (d.startswith('CVRTRT8P') and os.path.isdir(os.path.join(top_directory, d)))]
    subj_dirs = sorted(subj_dirs, key=lambda x: (x[0:11], x[-8:])) # sort first by subject ID then by date -> [Subj1 run1, Subj1 run2, Subj2 run1, Subj2 run2 ...]

    # ensure each subject has two runs
    subj_ids = [item[:11] for item in subj_dirs]
    counts = Counter(subj_ids)
    if not all(count == 2 for count in counts.values()):
        print("At least one subject has missing data. Check subject directories before proceeding.")
        sys.exit(1) 

    sum_data = None
    for subj_dir in subj_dirs:
        img_path = os.path.join(top_directory, subj_dir, path_to_data)
        if os.path.exists(img_path):    
            img = nib.load(img_path)
            img_data = img.get_fdata()
            img_data = np.nan_to_num(img_data)
        else:
            print(f"image data missing for subject {subj_dir}")
            sys.exit(1)
            
        # intitalize data array on first iteration
        if sum_data is None:
            sum_data = np.zeros_like(img_data)

        # sum img_data
        sum_data += img_data

    # Compute the average
    mean_data = sum_data / len(subj_dirs)

    # Save stats map as nifti file
    basename = os.path.basename(path_to_data)
    filename = basename.split('.nii')[0]    
        
    mean_img = nib.Nifti1Image(mean_data, img.affine, img.header) # Create a NIfTI image object that preserves spatial orientaion in original images.
    nib.save(mean_img, os.path.join(top_directory, filename + '_groupavg.nii')) # Save the image to a file

    return




        
parser = argparse.ArgumentParser(description="Compute group average of image data from top_directory/subj_dir/path_to_data.", formatter_class=RawTextHelpFormatter)

parser.add_argument('--top_directory', type=str, required=True, help='top directory where subjects data is found')
parser.add_argument('--path_to_data', type=str, required=True, help='path relative to top_directory/subject_directory to nifti image file to be used to compute group average')

args = parser.parse_args()


if __name__ == "__main__":
    computeAvg(args.top_directory, args.path_to_data)
