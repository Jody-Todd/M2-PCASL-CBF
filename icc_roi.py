#!/usr/bin/env python

# run conda activate jt_conda_env first

import numpy as np
import pandas as pd
import nibabel as nib
import pingouin as pg
import sys
import argparse
from argparse import RawTextHelpFormatter
import os


def computeROIICC(top_directory, path_to_roi):
    # compute ICC for a given roi using the pg.intraclass_corr function. 
    #
    # Parameters:
    #   top_directory: top directory where all subject data is stored
    #   path_to_roi: path to roi relative to top_directory/subject_directory
    #
    # Returns:
    #   None
    
    sys.stdout.reconfigure(line_buffering=True)
    
    data = []
    subj_dirs = [d for d in os.listdir(top_directory) if d.startswith('CVRTRT8P')]
    subj_dirs = sorted(subj_dirs, key=lambda x: (x[0:11], x[-8:])) # sort first by subject ID then by date -> [Subj1 run1, Subj1 run2, Subj2 run1, Subj2 run2 ...]
    
    # for specified ROI, loop through all subjects and compute ICC
    i = 0
    for subj_dir in subj_dirs:
        img_path = os.path.join(top_directory, subj_dir, path_to_roi)
        if os.path.exists(img_path):    
            
            # get mean of roi
            img_data = nib.load(img_path).get_fdata()
            img_data = np.nan_to_num(img_data)
            mean_img = np.mean( img_data[img_data != 0])
            
            # get SubjID
            subjID = subj_dir.split('_', 1)[0]
            date = subj_dir[-8:]
            
            # raters
            if i % 2 == 0:
                run = "run1"
            else:
                run = "run2"
            
            row = {'SubjID': subjID, 'Date': date, 'Mean': mean_img, 'Run': run}
            data.append(row)
            
        else:
            print(f"image data missing for subject {subj_dir}")
            sys.exit(1)

        i+=1
            
    # make dataframe
    df = pd.DataFrame(data)
    print(df)
    
    # compute ICC for specified roi using the pg.intraclass_corr function. if there are any mean values that are NAN, skip ICC calculation.
    roi = os.path.basename(path_to_roi)
    if df.isna().values.any():
        print(f"Dataframe for ROI {roi} contains NANs.", flush=True) # print error code to screen.
        contains_nans = True
    else:
        contains_nans = False
        
    ICC = pg.intraclass_corr(data=df, targets='SubjID', raters='Run', ratings='Mean')
    print(f"ICC computed with pengouin for ROI {roi}: \n {ICC}", flush=True) # choose ICC(2,1) -> equivalent to ICC(A,1) or two-way mixed effects, absolute agreement, single rater
    
    

    if args.write_file:
        # write outputs to file. check if the file exists, write header, then append ICC2 to the file.
        file_exists = os.path.isfile('/home/jtodd47/ebip_share/jtodd/CVRTRT/processing_scripts/M2-PCASL-CBF/icc_roi.txt')
        
        with open("icc_roi.txt", "a") as f:
            ICC2 = ICC[ICC.Type == 'ICC2']
            ICC2['ROI'] = roi
            ICC2 = ICC2[['ROI', 'Type', 'Description', 'ICC', 'F', 'df1', 'df2', 'pval', 'CI95%']]
            
            if not file_exists:
                f.write(f"{ICC2.to_string(index=False, header=True)} \n")
    
            elif file_exists and not contains_nans:
                f.write(f"{ICC2.to_string(index=False, header=False)} \n")
                f.flush()
                
            elif file_exists and contains_nans:
                ICC2['ICC'] = 'NA'
                f.write(f"{ICC2.to_string(index=False, header=False)} \n")
                f.flush()

    
    
    return




def str2bool(v):
    if isinstance(v, bool):
        return v
    if v.lower() in ('yes', 'true', 't', 'y', '1'):
        return True
    elif v.lower() in ('no', 'false', 'f', 'n', '0'):
        return False
    else:
        raise argparse.ArgumentTypeError('Boolean value expected.')



parser = argparse.ArgumentParser(description="Compute ICC for specified ROI top_directory/subj_dir/path_to_roi.", formatter_class=RawTextHelpFormatter)

parser.add_argument('--top_directory', type=str, required=True, help='top directory where subjects data is found.')
parser.add_argument('--path_to_roi', type=str, required=True, help='path relative to top_directory/subject_directory to nifti roi file to be used in computation of ICC.')
parser.add_argument('--write_file', type=str2bool, nargs='?', const=True, default=True,
                    help='Boolean flag: True or False. Default is True.')


args = parser.parse_args()

if __name__ == "__main__":
    computeROIICC(args.top_directory, args.path_to_roi)
