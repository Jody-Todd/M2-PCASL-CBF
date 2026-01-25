#!/bin/bash

# This script computes CBF from a single echo ASL acquisition. 
#
# Steps
#	1. T1 preprocessing (skull strip, intensity normalization, segmentation)
#	2. motion correction of ASL timeseries using asl_tools.m
#	3. filter motion estimates from ASL timeseries using asl_tools
#	4. cbf computation using equation in Alsop et al., 2021
#	5. perform anatomical functional coregistration
#	6. align masks from T1 to functional image space
#	7. mask outputs
#	8. calculate baseline measurements
#	9. plot motion parameters
#
# Parameters:
#	$1: path to ASL dicom (e.g. path to subject's CVR_lowres_mb2_nograppa_2echo_Mosaic) 
#	$2: path to T1 dicom
#	$3: path to store outputs
#

export s=0 # set FWHM parameter for ASL data [mm]

set -e 

export user=`whoami`
export OMP_NUM_THREADS=2
export MKL_NUM_THREADS=2
export DYLD_FALLBACK_LIBRARY_PATH=/usr/local/AFNI/linux_xorg7_64
export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:/home/$user/ebip_share/jtodd/CVRTRT/processing_scripts/M2-PCASL-CBF/libs

#echo $1; echo $2; echo $3

asl_dir=$1
t1_dir=$2
output_dir=$3


script_dir=$(dirname "$0")
if [[ $script_dir != /* ]]; then
   script_dir=`pwd`/$script_dir
fi

if [ ! -e $output_dir/temp ]; then
	mkdir -p $output_dir/temp
	mkdir -p $output_dir/output 
fi

cp $asl_dir/00001.dcm.nfo $output_dir/temp

# convert dicoms to nifti format
if [ ! -e $output_dir/temp/t1.nii ]; then
	dcm2niix -o $output_dir/temp -f echo%e -z n ${asl_dir}/*.dcm
	dcm2niix -o $output_dir/temp -f t1 -z n ${t1_dir}/*.dcm
	nifti_tool -mod_hdr -mod_field sform_code 1 -mod_field qform_code 1 -infiles $output_dir/temp/echo1.nii -overwrite

fi

# Preprocess T1
if [ ! -e $output_dir/temp/t1_ns.nii.gz ]; then 
	echo +* "Deoblique, unifize, skullstrip, and/or autobox anatomical, in starting directory (may take a little while)"
	3dUnifize -overwrite -prefix $output_dir/temp/t1_u.nii.gz $output_dir/temp/t1.nii
	3dSkullStrip -shrink_fac_bot_lim 0.3 -orig_vol -overwrite -prefix $output_dir/temp/t1_ns.nii.gz -input $output_dir/temp/t1_u.nii.gz
	3dAutobox -overwrite -prefix $output_dir/temp/t1_ns.nii.gz $output_dir/temp/t1_ns.nii.gz
	3dAutomask -prefix $output_dir/temp/brain_mask_anat.nii $output_dir/temp/t1_ns.nii.gz
	
	echo +* "Segment T1"
	fast -t 1 -n 3 -H 0.1 -I 4 -l 20.0 -g -o $output_dir/temp/t1_ns $output_dir/temp/t1_ns
fi


cd $script_dir


# motion correction
echo "++Remove motion contribution to ASL timeseries, smooth ASL data, Compute CBF+++++++++++++++++++"
/usr/local/MATLAB/R2023a/bin/matlab -nodisplay -r "addpath('/home/$user/ebip_share/jtodd/matlab/spm8/'); addpath('/home/$user/ebip_share/jtodd/matlab/asl_toolbox/'); asl_tools('$output_dir/temp/echo1.nii', $s); environment_config(); para = get_parameter('$output_dir/temp', 0); compute_cbf(para, '$output_dir/temp/srecho1.nii'); exit;"


echo "++Perform anatomical-functional coregistration+++++++++++++++++++"
# create a rough functional mask to remove background noise. helps with coregistration.
3dTstat -mean -prefix $output_dir/temp/mean_recho1.nii $output_dir/temp/recho1.nii
3dAutomask -prefix $output_dir/temp/mean_recho1_mask.nii -clfrac .45 $output_dir/temp/mean_recho1.nii
fslmaths $output_dir/temp/mean_cbf.nii -mas $output_dir/temp/mean_recho1_mask.nii $output_dir/temp/mean_cbf_rough_masked.nii

# register anatomical to the either smoothed or original rough-masked mean_cbf.nii.
fslmaths $output_dir/temp/mean_cbf_rough_masked.nii -s 3 $output_dir/temp/mean_cbf_rough_masked_smooth3.nii
flirt -in $output_dir/temp/t1_ns.nii -ref $output_dir/temp/mean_cbf_rough_masked.nii -omat $output_dir/temp/anat2func.mat -dof 6

# apply transformations to anatomical segmentations.
flirt -in $output_dir/temp/brain_mask_anat.nii -ref $output_dir/temp/mean_cbf.nii -interp nearestneighbour -applyxfm -init $output_dir/temp/anat2func.mat -out $output_dir/temp/brain_mask_func.nii
flirt -in $output_dir/temp/t1_ns_seg_0.nii -ref $output_dir/temp/mean_cbf.nii -interp nearestneighbour -applyxfm -init $output_dir/temp/anat2func.mat -out $output_dir/temp/csf_func.nii
flirt -in $output_dir/temp/t1_ns_seg_1.nii -ref $output_dir/temp/mean_cbf.nii -interp nearestneighbour -applyxfm -init $output_dir/temp/anat2func.mat -out $output_dir/temp/gm_func.nii
flirt -in $output_dir/temp/t1_ns_seg_2.nii -ref $output_dir/temp/mean_cbf.nii -interp nearestneighbour -applyxfm -init $output_dir/temp/anat2func.mat -out $output_dir/temp/wm_func.nii

# apply masks.
fslmaths $output_dir/temp/mean_cbf_rough_masked.nii -mas $output_dir/temp/brain_mask_func.nii $output_dir/temp/mean_cbf_masked.nii
fslmaths $output_dir/temp/mean_cbf.nii -mas $output_dir/temp/gm_func.nii $output_dir/temp/mean_cbf_gm.nii
fslmaths $output_dir/temp/mean_cbf.nii -mas $output_dir/temp/wm_func.nii $output_dir/temp/mean_cbf_wm.nii

fslmaths $output_dir/temp/cbf.nii -mas $output_dir/temp/brain_mask_func.nii $output_dir/temp/cbf_masked.nii
fslmaths $output_dir/temp/cbf.nii -mas $output_dir/temp/gm_func.nii $output_dir/temp/cbf_gm.nii
fslmaths $output_dir/temp/cbf.nii -mas $output_dir/temp/wm_func.nii $output_dir/temp/cbf_wm.nii

fslmaths $output_dir/temp/M0.nii -mas $output_dir/temp/brain_mask_func.nii $output_dir/temp/M0_masked.nii
fslmaths $output_dir/temp/delta_M.nii -mas $output_dir/temp/brain_mask_func.nii $output_dir/temp/delta_M_masked.nii
fslmaths $output_dir/temp/mean_delta_M.nii -mas $output_dir/temp/brain_mask_func.nii $output_dir/temp/mean_delta_M_masked.nii

# cp output files to $output_dir/output
cp $output_dir/temp/mean_cbf_masked.nii $output_dir/output/mean_cbf_masked.nii 
cp $output_dir/temp/mean_cbf_gm.nii $output_dir/output/mean_cbf_gm.nii
cp $output_dir/temp/mean_cbf_wm.nii $output_dir/output/mean_cbf_wm.nii
cp $output_dir/temp/cbf_masked.nii $output_dir/output/cbf_masked.nii
cp $output_dir/temp/cbf_gm.nii $output_dir/output/cbf_gm.nii
cp $output_dir/temp/cbf_wm.nii $output_dir/output/cbf_wm.nii

# get QC images for CBF
/usr/local/MATLAB/R2023a/bin/matlab -nodisplay -nosplash -r "plotQCResults('$output_dir/output/mean_cbf_masked.nii'); exit;"

# calculate baseline measurements
/usr/local/MATLAB/R2023a/bin/matlab -nodisplay -nosplash -r "calc_baseline('$output_dir'); exit"
rp_file=$(ls $output_dir/temp/rp_*.txt)
echo $rp_file
/usr/local/MATLAB/R2023a/bin/matlab -nodisplay -nosplash -r "plot_motion('$rp_file'); exit;"

# mask baseline data
fslmaths $output_dir/output/baselineCBF.nii -mas $output_dir/temp/gm_func.nii $output_dir/output/gm_baselineCBF.nii
fslmaths $output_dir/output/baselineCBF.nii -mas $output_dir/temp/wm_func.nii $output_dir/output/wm_baselineCBF.nii

# get functional to MNI transformation
flirt -in "$output_dir/output/mean_baselineCBF.nii" -ref "/usr/local/fsl/data/standard/MNI152_T1_2mm_brain" -omat "$output_dir/temp/func2MNI.mat" -out "$output_dir/output/mean_baselineCBF_MNI" -dof 12 -interp trilinear
convert_xfm -omat "$output_dir/temp/MNI2func.mat" -inverse "$output_dir/temp/func2MNI.mat"

