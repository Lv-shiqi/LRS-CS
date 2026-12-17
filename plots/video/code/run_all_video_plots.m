function run_all_video_plots(mode)
% Unified entry: validation is read-only and aborts on any inconsistency.
if nargin==0, mode="all"; end
cfg=video_plot_style;
if string(mode)=="visual"
    plot_video_visual(cfg);
    return
end
assert(string(mode)=="all",'Use run_all_video_plots or run_all_video_plots(''visual'').');
for folder=["figures/sr","figures/frames","figures/visual","figures/legends","preview"]
    path=fullfile(cfg.outputRoot,folder); if ~isfolder(path), mkdir(path); end
end
% Preserve previous generated figures before this rerun; never overwrite old PDFs.
pdfs=dir(fullfile(cfg.outputRoot,'figures','**','*.pdf'));
pngs=dir(fullfile(cfg.outputRoot,'preview','*.png'));
if ~isempty(pdfs)
    archive=fullfile(cfg.outputRoot,'previous_runs', ...
        char(datetime('now','Format','yyyyMMdd_HHmmss_SSS')));
    for i=1:numel(pdfs)
        source=fullfile(pdfs(i).folder,pdfs(i).name);
        relative=extractAfter(string(source),strlength(string(cfg.outputRoot))+1);
        target=fullfile(archive,relative);
        if ~isfolder(fileparts(target)), mkdir(fileparts(target)); end
        copyfile(source,target);
    end
    for i=1:numel(pngs)
        target=fullfile(archive,'preview',pngs(i).name);
        if ~isfolder(fileparts(target)), mkdir(fileparts(target)); end
        copyfile(fullfile(pngs(i).folder,pngs(i).name),target);
    end
end
inputPaths={fullfile(cfg.dataRoot,'01_采样率对比','两视频_五档采样率.csv'), ...
    fullfile(cfg.dataRoot,'02_SR10逐帧与第40帧','两视频_逐帧指标.csv'), ...
    fullfile(cfg.dataRoot,'02_SR10逐帧与第40帧','两视频_第40帧指标.csv')};
for d=1:2
    inputPaths{end+1}=fullfile(cfg.dataRoot,'02_SR10逐帧与第40帧',cfg.datasets(d),'frame40.mat');
    inputPaths{end+1}=fullfile(cfg.dataRoot,'03_重建视频',cfg.datasets(d),'SR10.mat');
end
hashes=cellfun(@fileHash,inputPaths,'UniformOutput',false);
S=readtable(inputPaths{1},'TextType','string');
F=readtable(inputPaths{2},'TextType','string');
P40=readtable(inputPaths{3},'TextType','string');
assert(height(S)==80 && height(F)==1024 && height(P40)==16,'Unexpected row counts.');
assert(all(isfinite(S{:,{'PSNR','SSIM'}}),'all') && all(S.NoiseStd==0));
assert(all(isfinite(F{:,{'PSNR','SSIM'}}),'all') && all(F.SamplingRatio==cfg.sr));
assert(all(P40.Frame==cfg.frame & P40.SamplingRatio==cfg.sr));
assert(all(ismember(S.Dataset,cfg.datasets)) && all(ismember(F.Dataset,cfg.datasets)) && all(ismember(P40.Dataset,cfg.datasets)));
assert(all(ismember(S.Method,cfg.dataMethods)) && all(ismember(F.Method,cfg.dataMethods)) && all(ismember(P40.Method,cfg.dataMethods)));
report=table();
for d=1:2
    dataset=cfg.datasets(d);
    f40=load(fullfile(cfg.dataRoot,'02_SR10逐帧与第40帧',dataset,'frame40.mat'));
    cube=load(fullfile(cfg.dataRoot,'03_重建视频',dataset,'SR10.mat'));
    assert(isequal(size(f40.reference),[144 176]) && isequal(size(f40.reconstruction),[144 176 8]));
    assert(isequal(size(cube.reference),[144 176 64]) && isequal(size(cube.reconstruction),[144 176 64 8]));
    assert(f40.Frame==cfg.frame && f40.SamplingRatio==cfg.sr && cube.SamplingRatio==cfg.sr);
    assert(isequal(f40.reference,cube.reference(:,:,cfg.frame)));
    assert(isequal(cube.frameIndices(:),(1:64)'));
    [ok,order]=ismember(cfg.dataMethods,string(f40.methods)); assert(all(ok) && numel(unique(order))==8);
    [ok,cubeOrder]=ismember(cfg.dataMethods,string(cube.methods)); assert(all(ok) && numel(unique(cubeOrder))==8);
    roi=cfg.roi.(dataset);
    assert(all(roi(:,1:2)>=1,'all') && all(roi(:,1)+roi(:,3)-1<=144) && all(roi(:,2)+roi(:,4)-1<=176));
    for k=1:8
        for rate=cfg.rates
            assert(nnz(S.Dataset==dataset & S.Method==cfg.dataMethods(k) & S.SamplingRatio==rate)==1,'Missing/duplicate SR row.');
        end
        frames=sortrows(F(F.Dataset==dataset & F.Method==cfg.dataMethods(k),:),'Frame');
        assert(isequal(frames.Frame,(1:64)'),'Missing/duplicate frame.');
        sr=S(S.Dataset==dataset & S.Method==cfg.dataMethods(k) & S.SamplingRatio==cfg.sr,:);
        frame=P40(P40.Dataset==dataset & P40.Method==cfg.dataMethods(k),:);
        assert(height(frame)==1);
        deltaMean=[mean(frames.PSNR)-sr.PSNR mean(frames.SSIM)-sr.SSIM];
        delta40=[frame.PSNR-frames.PSNR(cfg.frame) frame.SSIM-frames.SSIM(cfg.frame)];
        assert(all(abs([deltaMean delta40])<cfg.tolerance), ...
            'Data inconsistency: %s %s. Results were NOT changed.',dataset,cfg.dataMethods(k));
        assert(max(abs(cube.framePSNR(:,cubeOrder(k))-frames.PSNR))<cfg.tolerance);
        assert(max(abs(cube.frameSSIM(:,cubeOrder(k))-frames.SSIM))<cfg.tolerance);
        assert(isequal(f40.reconstruction(:,:,order(k)),cube.reconstruction(:,:,cfg.frame,cubeOrder(k))));
        assert(all(isfinite(cube.reconstruction(:,:,:,cubeOrder(k))),'all'));
        % Independent PSNR recomputation from each original reconstruction frame.
        mse=reshape(mean((cube.reference-cube.reconstruction(:,:,:,cubeOrder(k))).^2,[1 2]),[],1);
        p=-10*log10(mse); p(mse==0)=100;
        assert(max(abs(p-frames.PSNR))<cfg.tolerance,'Pixels and PSNR disagree.');
        r=table(dataset,cfg.labels(k),deltaMean(1),deltaMean(2),delta40(1),delta40(2), ...
            'VariableNames',{'Dataset','Method','MeanPSNRDelta','MeanSSIMDelta','Frame40PSNRDelta','Frame40SSIMDelta'});
        report=[report;r]; %#ok<AGROW>
    end
    clear cube f40
end
writetable(report,fullfile(cfg.outputRoot,'preview','data_consistency.csv'));
plot_video_sr(cfg,S);
plot_video_frames(cfg,F);
plot_video_visual(cfg,P40);
finalHashes=cellfun(@fileHash,inputPaths,'UniformOutput',false);
assert(isequal(hashes,finalHashes),'An input file changed during plotting.');
hashReport=table(string(inputPaths(:)),string(hashes(:)),string(finalHashes(:)), ...
    'VariableNames',{'InputFile','BeforeSHA256','AfterSHA256'});
writetable(hashReport,fullfile(cfg.outputRoot,'preview','input_integrity.csv'));
fid=fopen(fullfile(cfg.outputRoot,'preview','MATLAB_validation.txt'),'w');
fprintf(fid,'PASS: 80 SR rows, 1024 frame rows, 16 frame40 rows.\n');
fprintf(fid,'Tolerance %.1e; max mean delta %.12g; max frame40 delta %.12g.\n', ...
    cfg.tolerance,max(abs(report{:,3:4}),[],'all'),max(abs(report{:,5:6}),[],'all'));
fprintf(fid,'All source images, method mappings, frame PSNR and MAT frame SSIM validated.\n');
fprintf(fid,'Seven input files have identical SHA256 before and after plotting.\n');
fprintf(fid,'MATLAB %s. Completed %s.\n',version,char(datetime('now')));
fclose(fid);
fprintf('ALL_VIDEO_PLOTS_VERIFIED: %s\n',cfg.outputRoot);
end

function result=fileHash(path)
digest=java.security.MessageDigest.getInstance('SHA-256');
fid=fopen(path,'rb'); assert(fid>=0); cleanup=onCleanup(@() fclose(fid));
while ~feof(fid)
    data=fread(fid,1048576,'*uint8'); digest.update(data);
end
result=lower(reshape(dec2hex(typecast(digest.digest(),'uint8'),2).',1,[]));
end
