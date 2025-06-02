function asl_tools(img_path)
% realign and filter motion from ASL timeseries using the asl toolbox
%
% Parameters:
%	img_path: absolute path of images to realign


% load spm defaults
global defaults;
spm_defaults;

% Get realignment defaults
defs = defaults.realign;

[path, filename, ext] = fileparts(img_path);

% set spm realign flags
reaFlags = struct(...
    'quality', 1,...  			  % estimation quality
    'fwhm', 3,...                         % smooth before calculation
    'rtm', 1,...                          % whether to realign to mean
    'PW',''...                            %
    );

spm_realign_asl(img_path, reaFlags);

% set spm reslice flags
resFlags = struct(...
    'interp', 3,...                       % cubic interpolation
    'wrap', defs.write.wrap,...           % wrapping info (ignore...)
    'mask', defs.write.mask,...           % masking (see spm_reslice)
    'which',2,...                         % write reslice time series for all images
    'mean',1);                            % do write mean image


spm_reslice(img_path, resFlags);
ASLtbx_asltemporalfiltering(fullfile(path, ['r', filename, ext]));

