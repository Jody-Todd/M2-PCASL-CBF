#!/usr/bin/env python

# run conda activate jt_conda_env first

import numpy as np
import pandas as pd
import os
import nibabel as nib
import pingouin as pg
from collections import Counter
import sys
import matplotlib.pyplot as plt
import argparse
from argparse import RawTextHelpFormatter

def computeICCmap(top_directory, path_to_data):
    # This function computes the voxelwise ICC map for all images found in top_directory/subject_directory/path_to_data and saves the map in 
    # nifti format.
    #
    # Parameters:
    #   top_directory: top directory where all subject data is stored
    #   path_to_data: path relative to top_directory/subject_directory to image data
    #
    # Returns:
    #   ICC: ICC map as a 3D numpy array. 
    
    print("Computing ICC map")

    subj_dirs = [d for d in os.listdir(top_directory) if d.startswith('CVRTRT8P')]
    subj_dirs = sorted(subj_dirs, key=lambda x: (x[0:11], x[-8:])) # sort first by subject ID then by date -> [Subj1 run1, Subj1 run2, Subj2 run1, Subj2 run2 ...]

    # ensure each subject has two runs
    subj_ids = [item[:11] for item in subj_dirs]
    counts = Counter(subj_ids)
    if not all(count == 2 for count in counts.values()):
        print("At least one subject has missing data. Check subject directories before proceeding.")
        sys.exit(1) 

    # construct data array of shape (num_voxels x num_subjects x num_runs)
    i = 0
    j = 0
    k = 0
    for subj_dir in subj_dirs:
        img_path = os.path.join(top_directory, subj_dir, path_to_data)
        if os.path.exists(img_path):    
            img = nib.load(img_path)
            img_data = img.get_fdata()
            img_data = np.nan_to_num(img_data)
            nx,ny,nz = img_data.shape
            img_data = img_data.reshape(nx*ny*nz)
        else:
            print(f"image data missing for subject {subj_dir}")
            sys.exit(1)
            
        # intitalize data array on first iteration
        if i == 0:
            num_subj = int(len(subj_dirs)/2)
            data = np.zeros((nx*ny*nz,num_subj,2)) # (num_voxels x num_subjects x num_runs)
            
        data[:,j,k] = img_data

        i+=1
        # even values of i correspond to run1. odd values correspond to run2.
        if i % 2 == 0:
            k = 0    
            j += 1
        else:
            k = 1
            

    # compute ICC using vectorized implementation on the constructed data array
    subj_mean = np.mean(data,2) # (num_vox x num_subj)
    grand_mean = (np.mean(data, (1,2))).reshape((nx*ny*nz,1)) # (num_vox,1)

    SSR = np.sum(2*(subj_mean-grand_mean)**2, 1).reshape((nx*ny*nz,1)) # (num_vox x 1)
    MSR = SSR/(num_subj-1) # (num_vox x 1)

    k = 2 # num_measurements pre subject

    run1_mean = (np.mean(data[:,:,0], 1)).reshape((nx*ny*nz,1))
    run2_mean = (np.mean(data[:,:,1], 1)).reshape((nx*ny*nz,1))
    SSC = num_subj*(run1_mean - grand_mean)**2 + num_subj*(run2_mean - grand_mean)**2 # (num_vox x 1)
    MSC = SSC/(k-1)

    N = num_subj*2
    SST = (np.var(data, (1,2), ddof=1)*(N-1)).reshape((nx*ny*nz,1))
    MSE = (SST - MSR*(num_subj-1) - MSC*(k-1))/((k-1)*(num_subj-1))

    ICC = (MSR-MSE)/(MSR + (k-1)*MSE + (k/num_subj)*(MSC-MSE)) # (num_vox x 1)
    ICC = ICC.reshape((nx,ny,nz)) # (nx,ny,nz)

    # Save ICC map as nifti file
    basename = os.path.basename(path_to_data)
    filename = basename.split('.nii')[0]    
        
    ICC_img = nib.Nifti1Image(ICC, img.affine, img.header) # Create a NIfTI image object that preserves spatial orientaion in original images.
    nib.save(ICC_img, os.path.join(top_directory, filename + '_ICC.nii')) # Save the image to a file

    #plt.imshow(ICC[:,:,10])
    #plt.show()

    return ICC



def QC(vox_coord, top_directory, path_to_data):
    # compute ICC for a given voxel using the pg.intraclass_corr function. Used during testing
    #
    # Parameters:
    #   voxel: x,y,z coordinate of voxel to compute ICC for.
    #   top_directory: top directory where all subject data is stored
    #   path_to_data: path relative to top_directory/subject_directory to image data
    #
    # Returns:
    #   None
    
    print("Quality checking ICC map.")

    x = vox_coord[0]
    y = vox_coord[1]
    z = vox_coord[2]
    
    data = []
    subj_dirs = [d for d in os.listdir(top_directory) if d.startswith('CVRTRT8P')]
    subj_dirs = sorted(subj_dirs, key=lambda x: (x[0:11], x[-8:])) # sort first by subject ID then by date -> [Subj1 run1, Subj1 run2, Subj2 run1, Subj2 run2 ...]
    
    i = 0
    for subj_dir in subj_dirs:
        img_path = os.path.join(top_directory, subj_dir, path_to_data)
        if os.path.exists(img_path):    
            img_data = nib.load(img_path).get_fdata()
            img_data = np.nan_to_num(img_data)
            vox_val = img_data[x,y,z]
            
            # get SubjID
            subjID = subj_dir.split('_', 1)[0]
            date = subj_dir[-8:]
            
            if i % 2 == 0:
                run = "run1"
            else:
                run = "run2"
            
            row = {'SubjID': subjID, 'Date': date, 'VoxValue': vox_val, 'Run': run}
            data.append(row)
            
        else:
            print(f"image data missing for subject {subj_dir}")
            sys.exit(1)

        i+=1
            
    # make dataframe
    df = pd.DataFrame(data)
    print(df)
    
    # compute ICC for specified voxel using the pg.intraclass_corr function
    ICC = pg.intraclass_corr(data=df, targets='SubjID', raters='Run', ratings='VoxValue')
    print(f"ICC computed with pengouin for voxel {x},{y},{z}: \n {ICC}") # choose ICC(2,1) -> equivalent to ICC(A,1) or two-way mixed effects, absolute agreement, single rater

    
    ICC_man = computeICCmap(top_directory, path_to_data)
    print(f"ICC computeed manually for voxel {x},{y},{z}: \n {ICC_man[x,y,z]}")
    
    return


'''
# Perform QC during testing
vox_coord = [35,23,10]
x = vox_coord[0]
y = vox_coord[1]
z = vox_coord[2]

QC(vox_coord, top_directory) # from pg
print(f"Manual ICC for voxel {x},{y},{z}: {ICC[x,y,z]}") # manual

#MSR = MSR.reshape((nx,ny,nz))
#MSE = MSE.reshape((nx,ny,nz))
#MSC = MSC.reshape((nx,ny,nz))

#print(f"MSR: {MSR[x,y,z]}")
#print(f"MSE: {MSE[x,y,z]}")
#print(f"MSC: {MSC[x,y,z]}")
'''


        
        
parser = argparse.ArgumentParser(description="Compute voxelwise ICC map of image data from top_directory/subj_dir/path_to_data.", formatter_class=RawTextHelpFormatter)

parser.add_argument('--top_directory', type=str, required=True, help='top directory where subjects data is found')
parser.add_argument('--path_to_data', type=str, required=True, help='path relative to top_directory/subject_directory to nifti image file to be used in computation of ICC map')

args = parser.parse_args()


# run either QC() or computeICCmap() for getting the ICC map, but not both. computeICCmap() is called in QC().
if __name__ == "__main__":
    vox_coord = [35,23,10]
    #QC(vox_coord, args.top_directory, args.path_to_data)
    computeICCmap(args.top_directory, args.path_to_data)
