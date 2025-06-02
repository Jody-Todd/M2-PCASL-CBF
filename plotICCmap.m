function plotQCResults(image_dir)

addpath('/home/jtodd47/ebip_share/jtodd/matlab/slice_overlay');
addpath('/home/jtodd47/ebip_share/jtodd/matlab/spm12');

h=figure;
set(h, 'Visible', 'off');
clear global SO;
global SO;
SO.img(1).vol = spm_vol(image_dir);
SO.img(1).range = [0 1];
SO.img(1).prop = Inf;
SO.img(1).cmap = hot;
SO.cbar = 1;
SO.transform = 'axial';
SO.slices = 6:8:80;
slice_overlay;
parent_dir = fileparts(image_dir);
print(h,'-djpeg','-r150',[parent_dir, '/ICC_manmed3v_MNI_smooth6_hot.jpg']);

% plot histogram
f=figure;
set(f, 'Visible', 'off');
data = spm_read_vols(spm_vol(image_dir));

% Remove non-brain values (e.g., zero or NaN values)
data = data(~isnan(data) & data ~= 0);

histogram(data, 'BinWidth', 0.05); % Adjust BinWidth or number of bins as needed
xlabel('Intensity');
ylabel('Frequency');
title('Histogram of Image Intensities');
print(f, '-djpeg', '-r150', [parent_dir, '/ICC_manmed3v_MNI_smooth6_hist.jpg']);
