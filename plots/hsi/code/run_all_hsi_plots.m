function run_all_hsi_plots(mode)
% Read-only validation. No sampling-ratio plots or model runs.
if nargin==0,mode="all";end
assert(ismember(string(mode),["all","visual","bands"]));
cfg=hsi_plot_style;
if ~isempty(dir(fullfile(cfg.outputRoot,'figures','**','*.pdf')))
    archive=fullfile(cfg.outputRoot,'previous_runs',char(datetime('now','Format','yyyyMMdd_HHmmss_SSS')));
    if ~isfolder(archive),mkdir(archive);end
    copyfile(fullfile(cfg.outputRoot,'figures'),fullfile(archive,'figures'));
end
for folder=["figures/bands","figures/legends","figures/visual/individual","preview"]
    f=fullfile(cfg.outputRoot,folder);if ~isfolder(f),mkdir(f);end
end
B=readtable(fullfile(cfg.dataRoot,'02_逐波段指标','10%_八方法逐波段指标.csv'),'TextType','string');
P=readtable(fullfile(cfg.dataRoot,'04_10%第93波段','10%第93波段_指标.csv'),'TextType','string');
S=readtable(fullfile(cfg.dataRoot,'01_采样率指标','10%_八方法汇总.csv'),'TextType','string');
assert(height(B)==2760 && height(P)==16 && height(S)==16);
assert(all(B.SamplingRatio==.1) && all(P.SamplingRatio==.1 & P.Band==93));
assert(all(isfinite(B{:,{'PSNR','SSIM','ERGAS'}}),'all'));
report=table();
for d=1:2
    ds=cfg.datasets(d);
    ref=load(fullfile(cfg.dataRoot,'03_重建张量',ds,'reference.mat'),'reference');
    ref93=load(fullfile(cfg.dataRoot,'04_10%第93波段',ds,'reference.mat'));
    assert(isequal(size(ref.reference),[cfg.spatialSizes(d) cfg.spatialSizes(d) cfg.bandCounts(d)]));
    assert(isequal(ref.reference(:,:,93),ref93.reference));
    for k=1:8
        method=cfg.dataMethods(k);
        band=sortrows(B(B.Dataset==ds & B.Method==method,:),'Band');
        p=P(P.Dataset==ds & P.Method==method,:);s=S(S.Dataset==ds & S.Method==method,:);
        assert(height(p)==1 && height(s)==1 && isequal(band.Band,(1:cfg.bandCounts(d))'));
        tensor=load(fullfile(cfg.dataRoot,'03_重建张量',ds,'SR10',method+".mat"));
        slice=load(fullfile(cfg.dataRoot,'04_10%第93波段',ds,method+".mat"));
        assert(string(tensor.Method)==method && string(slice.Method)==method);
        assert(tensor.SamplingRatio==.1 && slice.SamplingRatio==.1 && slice.BandIndex==93);
        assert(isequal(tensor.X_rec(:,:,93),slice.X_rec) && isequal(slice.reference,ref93.reference));
        v=[mean(band.PSNR) mean(band.SSIM) sqrt(mean(band.ERGAS.^2))];
        assert(max(abs(v-[s.PSNR s.SSIM s.ERGAS]))<cfg.tolerance);
        assert(max(abs(band.PSNR-tensor.bandPSNR(:)))<cfg.tolerance);
        assert(max(abs(band.SSIM-tensor.bandSSIM(:)))<cfg.tolerance);
        assert(max(abs(band.ERGAS-tensor.bandERGAS(:)))<cfg.tolerance);
        vals=[band.PSNR(93) band.SSIM(93) band.ERGAS(93)];
        delta=vals-[p.PSNR_Band93 p.SSIM_Band93 p.ERGAS_Band93];
        assert(max(abs(delta))<cfg.tolerance);
        assert(max(abs(vals-[slice.PSNR slice.SSIM slice.ERGAS]))<cfg.tolerance);
        mse=reshape(mean((ref.reference-tensor.X_rec).^2,[1 2]),[],1);
        pixelPSNR=-10*log10(mse);pixelPSNR(mse==0)=100;
        assert(max(abs(pixelPSNR-band.PSNR))<cfg.tolerance);
        report=[report;table(ds,cfg.labels(k),p.PSNR_Band93,p.SSIM_Band93,p.ERGAS_Band93, ...
            'VariableNames',{'Dataset','Method','PSNR_Band93','SSIM_Band93','ERGAS_Band93'})]; %#ok<AGROW>
        clear tensor slice
    end
end
writetable(report,fullfile(cfg.outputRoot,'preview','band93_metrics_verified.csv'));
if string(mode)~="visual",plot_hsi_bands(cfg,B);end
if string(mode)~="bands",plot_hsi_visual(cfg);end
fprintf('HSI_PLOTS_VERIFIED: 10%% sampling, band 93; mode %s.\n',mode);
end
