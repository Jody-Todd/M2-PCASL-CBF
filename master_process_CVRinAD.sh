#!/bin/bash

# --- Configuration ---
ROOT_DATA_DIR="/home/jtodd47/qiu_data/QIUTEST"
OUTPUT_ROOT_DIR="/home/jtodd47/ebip_share/jtodd/CVRTRT/processing_scripts/M2-PCASL-CBF/CVRinAD_NONE"
PROCESS_SCRIPT="./process_asl.sh" # Ensure this script is in the same directory or in your PATH

# Check if the process script exists
if [ ! -f "$PROCESS_SCRIPT" ]; then
    echo "Error: Processing script '$PROCESS_SCRIPT' not found in the current directory."
    echo "Please create './process_asl.sh' before running."
    exit 1
fi

echo "Starting batch processing for CVRinAD subjects..."
echo "---"

SUBJECT_PATHS=(
	    "/home/jtodd47/qiu_data/QIUTEST/CVRinAD-096_1033_AWP16602520240608"  
	    "/home/jtodd47/qiu_data/QIUTEST/CVRinAD-109_0935_AWP16602520240831"  
	    "/home/jtodd47/qiu_data/QIUTEST/CVRinAD-103_1452_AWP16602520240722"
	    "/home/jtodd47/qiu_data/QIUTEST/CVRinAD-116_0831_AWP16602520241012" 
	    "/home/jtodd47/qiu_data/QIUTEST/CVRinAD-112_1459_AWP16602520240924"
	    "/home/jtodd47/qiu_data/QIUTEST/CVRinAD-113_1043_AWP16602520240928"  
	    "/home/jtodd47/qiu_data/QIUTEST/CVRinAD-117_0806_AWP16602520241026"
	    "/home/jtodd47/qiu_data/QIUTEST/CVRinAD-119_0935_AWP16602520241109"
	    "/home/jtodd47/qiu_data/QIUTEST/CVRinAD-122_1611_AWP16602520241109"  
	    )

for PATH_TO_SUBJ_DIR in "${SUBJECT_PATHS[@]}"; do
 
        # Extract the subject ID part to build the output path
        SUBJ_DIR_NAME=$(basename "$PATH_TO_SUBJ_DIR")

        # Define the desired final output directory
        OUTPUT_DIR="$OUTPUT_ROOT_DIR/$SUBJ_DIR_NAME"

	if [ -e "$OUTPUT_DIR/output/mean_baselineCBF_MNI.nii.gz" ]; then
		# already processed
		echo "skipping $SUBJ_DIR_NAME"
		continue
	fi

        # Search for the CVR directory (Pattern: CVR_lowres_mb2_nograppa_2echo_Mosaic_[6-7])
        # We use a pattern match to find the specific CVR subdirectory within the subject's folder.
        CVR_DIR_NAME=$(find "$PATH_TO_SUBJ_DIR" -maxdepth 1 -type d -name "CVR_lowres_mb2_nograppa_2echo_Mosaic_[0-9]*"  | grep -v "_2$" | head -n 1)
        CVR_DIR_NAME=$(basename "$CVR_DIR_NAME")

        # Search for the T1 directory (Pattern: T1_MPRAGE_SAG1MMisoMSV21_[8-10])
        # We search for the specific T1 structural scan directory.
        T1_DIR_NAME=$(find "$PATH_TO_SUBJ_DIR" -maxdepth 1 -type d -name "T1_MPRAGE_SAG1MMisoMSV21_[0-9]*")
        T1_DIR_NAME=$(basename "$T1_DIR_NAME")

        # --- Validation ---
        if [ -z "$CVR_DIR_NAME" ] || [ -z "$T1_DIR_NAME" ]; then
            echo "Warning: Skipped $SUBJ_DIR_NAME. Could not find both CVR and T1 directories."
            echo "   CVR found: $CVR_DIR_NAME"
            echo "   T1 found:  $T1_DIR_NAME"
            echo "---"
            continue
        fi

        # Create the output directory if it doesn't exist
        mkdir -p "$OUTPUT_DIR"

        echo "Processing Subject: $SUBJ_DIR_NAME"
        echo "  - CVR Input Dir: $CVR_DIR_NAME"
        echo "  - T1 Input Dir:  $T1_DIR_NAME"
        echo "  - Output Dir:    $OUTPUT_DIR"

        # Execute the process_asl.sh script with the required arguments
        # The script syntax requested is: ./process_asl.sh $CVR_dir $T1_dir $output_dir
        "$PROCESS_SCRIPT" "$PATH_TO_SUBJ_DIR/$CVR_DIR_NAME" "$PATH_TO_SUBJ_DIR/$T1_DIR_NAME" "$OUTPUT_DIR"

        # Check the exit status of the processing script
        if [ $? -ne 0 ]; then
            echo "Error: ./process_asl.sh failed for $SUBJ_DIR_NAME. Stopping batch."
            exit 1
        fi
        echo "---"

done

echo "Batch processing complete."
