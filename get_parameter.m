function [ para ] = get_parameter( recon_dir_or_file, minTR )
%GET_PARAMETER Summary of this function goes here
%   Detailed explanation goes here
    if (recon_dir_or_file(end-3:end) == '.dat')
        hdr = rdMeasEPIHeader(recon_dir_or_file,[],false,[]);
        mrprot = hdr.mrprot;
    elseif (exist([recon_dir_or_file,'/00001.dcm.nfo'], 'file') == 2)
        fid=fopen([recon_dir_or_file,'/00001.dcm.nfo']);
        mparr = fread(fid, inf, 'uint8=>char');
        fclose(fid);
        mrprot=parse_mrprot(mparr);
    else
        d = dir([recon_dir_or_file,'/*mrprot.mat']);
        load([d.folder, '/', d.name]);
    end

    para.TR=mrprot.alTR(1)/1e6;
    para.mb_factor = mrprot.sWiPMemBlock.alFree(2);
    if (para.mb_factor == 0)
        para.mb_factor = 1;
    end
    para.label_duration=mrprot.sWiPMemBlock.adFree(10)*(mrprot.sWiPMemBlock.adFree(11))/1e6;
    para.post_label_delay=mrprot.sWiPMemBlock.adFree(9)/1e6;
    para.pre_label_delay=mrprot.sWiPMemBlock.adFree(12)/1e6;
    if (minTR > 0)
        para.minTR=minTR;
    else
        para.minTR = para.TR;
    end
    para.TE = mrprot.alTE/1e6;
    para.n_slices = mrprot.sSliceArray.lSize;
end

