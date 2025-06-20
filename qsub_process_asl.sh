#!/bin/bash

# This script takes as input a list of text files of the dicom paths of subject data to process. The script contains the necessary logic to select the CVR and T1 dicom paths that will be passed to process_asl.sh in qsubWorker.sh.

# Parameters:
#	$1: text file containing paths to subject dicom folders 
#	$2: path to store outputs
#

if [ $# -lt 2 ]; then
  echo "$0 <text file of paths/to/subject/dicoms> <path/to/store/outputs>"
  exit
fi

for caseDir in `cat $1`; do
 

# parameters used in process_asl.sh:
#asl_dicom_dir=$(ls -d ${caseDir}/m2_pcasl* | head -1)	# 1st echo
#asl_dicom_dir=$(ls -d ${caseDir}/m2_pcasl* | sed -n '2p')	# 2nd echo 
asl_dicom_dir=`/bin/ls -d ${caseDir}/CVR*_Mosaic_* | head -1`
output_dir=$2/$(basename "$caseDir")

if [ -e $output_dir ]; then
  continue
  echo "${ouput_dir} already processed. Some files may be overwritten"
fi

t1_dicom_dir=$(ls -d $caseDir/T1_*SAG1MMisoMSV21_[0-9]*)
num_t1_dirs=$(ls -d $t1_dicom_dir | wc -l)

# if num_t1_dirs > 0, skip
if [ $num_t1_dirs -gt 1 ]; then
  echo "more than 1 T1 dicom directory found for $caseDir, skipping"
  continue
fi

# if the T1 regular expression returns empty, skip.
if [[ -z ${t1_dicom_dir} ]]; then
  echo "T1 regular expression returned empty, skipping"
  continue
fi

# if $asl_dicom_dir is empty, skip this subject
if [[ -z ${asl_dicom_dir} ]]; then
  echo "Couldn't find ASL directory in ${caseDir}, skipping"
  continue
fi


if [ ! -e $output_dir ]; then
  mkdir -p $output_dir
fi

# node27, node28, and node5 do not have python2 and should be excluded in qsub
# node11, node12, node13, node14, node15, node16, node22, node7 do not have or cannot find gsl (necessary for 3DSkullStrip) and should be excluded.

qsub \
-l hostname='!node27&!node28&!node5&!node11&!node12&!node13&!node14&!node15&!node16&!node7&!node22&!master2&!node21' \
-o $output_dir/process.log \
-e $output_dir/process.err \
/home/jtodd47/ebip_share/jtodd/CVRTRT/processing_scripts/M2-PCASL-CBF/qsubWorker.sh $caseDir $asl_dicom_dir $t1_dicom_dir $output_dir 

touch $output_dir/process_asl.submitted

done


