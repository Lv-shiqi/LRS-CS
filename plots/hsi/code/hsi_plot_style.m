function cfg=hsi_plot_style
releaseRoot=fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));
cfg.outputRoot=fullfile(releaseRoot,'outputs','hsi');
cfg.dataRoot=fullfile(releaseRoot,'data','paper_hsi');
cfg.datasets=["DCMall","Urbanpart"];
cfg.dataMethods=["SparCS","TVAL3","JTTV","TNN","TCTV-DCT","TCTV-DFT","RTCS","LRS-TCTV-CS"];
cfg.labels=["SparCS","TVAL3","JTTV","TNN","TCTV-DCT","TCTV-DFT","RTCS","LRS-CS"];
cfg.sr=.1; cfg.band=93; cfg.bandCounts=[160 185]; cfg.spatialSizes=[200 256];
cfg.colors=[.12 .12 .12;.85 .45 0;.55 .30 .70;0 .40 .70;0 .60 .65;.10 .55 .30;.45 .45 .45;.84 .12 .16];
cfg.lineStyles={'--',':','-.','--','-.','-',':','-'};
cfg.lineWidths=[1.05 1.05 1.05 1.05 1.05 1.05 1.15 1.65];
cfg.font='Times New Roman'; cfg.fontSize=8;
cfg.panelSize=[8.65 5.8]; cfg.axesPosition=[1.20 1.00 7.15 4.50];
cfg.legendSize=[17.8 1.15]; cfg.pngDpi=300;
cfg.grayLimits=[0 1]; cfg.visualWidthCm=4.8;
% ROI and inset: [starting row starting column height width], one-based.
cfg.roi.DCMall=[88 58 20 20];
cfg.roi.Urbanpart=[47 30 24 24];
cfg.roiZoom=3;
cfg.inset.DCMall=[137 137 60 60];
cfg.inset.Urbanpart=[181 181 72 72];
% IEEE Access: 177.53 mm text width; each of nine panels is 0.108 linewidth.
% PDF stroke units are 1/72 inch (bp); compensate for LaTeX downscaling.
cfg.visualDisplayWidthCm=17.753*.108;
cfg.finalFrameWidth=.6;
cfg.roiColor=[1 0 0];
cfg.frameWidth=cfg.finalFrameWidth*cfg.visualWidthCm/cfg.visualDisplayWidthCm;
cfg.previewScale=4;
cfg.tolerance=1e-7;
end
