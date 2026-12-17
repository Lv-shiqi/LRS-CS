function cfg = video_plot_style
% Central configuration. ROI format: [row column height width], one-based.
releaseRoot=fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));
cfg.outputRoot=fullfile(releaseRoot,'outputs','video');
cfg.dataRoot=fullfile(releaseRoot,'data','paper_video');
cfg.datasets = ["Container","News"];
cfg.dataMethods = ["TV-DCT","MC-BCS-SPL","3DTV","TNN", ...
    "TCTV-DCT","TCTV-DFT","RTCS","LRS-TCTV-CS"];
cfg.labels = ["TV-DCT","MC-BCS-SPL","3DTV","TNN", ...
    "TCTV-DCT","TCTV-DFT","RTCS","LRS-CS"];
cfg.rates = [0.01 0.05 0.10 0.20 0.30];
cfg.sr = 0.10;
cfg.frame = 40;
cfg.frames = 64;
cfg.font = 'Times New Roman';
cfg.fontSize = 8;
cfg.colors = [0.12 0.12 0.12; 0.85 0.45 0.00; 0.55 0.30 0.70; ...
    0.00 0.40 0.70; 0.00 0.60 0.65; 0.10 0.55 0.30; ...
    0.45 0.45 0.45; 0.84 0.12 0.16];
cfg.lineStyles = {'--',':','-.','--','-.','-',':','-'};
cfg.markers = {'o','s','^','d','v','>','p','o'};
cfg.lineWidths = [1.05 1.05 1.05 1.05 1.05 1.05 1.15 1.65];
% Physical dimensions in cm: all eight curve PDFs use exactly these values.
cfg.panelSize = [8.65 5.80];
cfg.axesPosition = [1.20 1.00 7.15 4.50];
cfg.legendSize = [17.80 1.15];
cfg.visualWidthCm = 4.8; % Individual height follows the 176:144 ratio.
cfg.pngDpi = 300;
cfg.grayLimits = [0 1];
% One ROI per video: [row column height width], one-based original pixels.
cfg.roi.Container = [32 55 20 20];
cfg.roi.News = [104 26 18 18];
cfg.roiZoom = 3;
% Inset in ORIGINAL image coordinates; 4-pixel right/bottom margins.
cfg.inset.Container = [81 113 60 60];
cfg.inset.News = [87 119 54 54];
% Match HSI: IEEE Access text width 177.53 mm, panel width 0.108 linewidth.
% PDF stroke units are 1/72 inch (bp); compensate for LaTeX downscaling.
cfg.visualDisplayWidthCm = 17.753*.108;
cfg.finalFrameWidth = .6;
cfg.roiColor = [1 0 0];
cfg.visualFrameLineWidth = cfg.finalFrameWidth*cfg.visualWidthCm/cfg.visualDisplayWidthCm;
cfg.visualPreviewScale = 4; % Exact nearest-neighbor PNG: 704x576 pixels.
cfg.tolerance = 1e-7;
end
