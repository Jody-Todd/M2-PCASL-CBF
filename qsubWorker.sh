#!/bin/bash

# $ -o ~/logfile/output_${1}.txt
# $ -e ~/logfile/error_${1}.txt
#$ -S /bin/sh
#$ -q long.q

#BATCH --time=30:00:00   # walltime
#SBATCH --ntasks=1   # number of processor cores (i.e. tasks)
#SBATCH --nodes=1   # number of nodes
#SBATCH --mem-per-cpu=16384M  # memory per CPU core


# Set the max number of threads to use for programs using OpenMP.
#export OMP_NUM_THREADS=$SLURM_CPUS_ON_NODE

# LOAD ENVIRONMENTAL VARIABLES


source ~/.bash_profile
export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:/usr/lib64/
export SUBJECTS_DIR=$1
export asl_dicom_dir=$2
export t1_dicom_dir=$3
export output_dir=$4

#var='id -un'

# INSERT CODE, AND RUN YOUR PROGRAMS HERE

cd ~/ebip_share/jtodd/CVRTRT/processing_scripts/M2-PCASL-CBF
./process_asl.sh $asl_dicom_dir $t1_dicom_dir $output_dir 
touch $output_dir/process_asl.done
