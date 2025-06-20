#!/bin/bash 

topDir=$1

for caseDir in $(ls $topDir); do

	if [[ $caseDir == *CVRTRT8P* ]]; then
		rm -r $topDir/$caseDir/output
		cp -r ~/ebip_share/jtodd/CVRTRT/processing_scripts/mc_comparison/M2PCASL_CBF_LOWRES_CLF.45_nor_common/$caseDir/spm_realign_asl/fwhm5/gauss $topDir/$caseDir/
		mv $topDir/$caseDir/gauss $topDir/$caseDir/output

		cp ~/ebip_share/jtodd/CVRTRT/processing_scripts/mc_comparison/M2PCASL_CBF_LOWRES_CLF.45_nor_common/$caseDir/spm_realign_asl/fwhm5/gauss/*echo1* $topDir/$caseDir/temp
	       cp ~/ebip_share/jtodd/CVRTRT/processing_scripts/mc_comparison/M2PCASL_CBF_LOWRES_CLF.45_nor_common/$caseDir/spm_realign_asl/fwhm5/rp_echo1.txt $topDir/$caseDir/temp
	       
	fi
done
