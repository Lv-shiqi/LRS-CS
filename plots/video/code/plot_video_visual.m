function plot_video_visual(cfg,P40)
% Eighteen independent, borderless images. NO labels, metrics or axes.
% Composition, PNG and native-image/vector PDF writing are all MATLAB.
if nargin<1, cfg=video_plot_style; end
if nargin<2
    P40=readtable(fullfile(cfg.dataRoot,'02_SR10逐帧与第40帧', ...
        '两视频_第40帧指标.csv'),'TextType','string');
end
F=readtable(fullfile(cfg.dataRoot,'02_SR10逐帧与第40帧', ...
    '两视频_逐帧指标.csv'),'TextType','string');
assert(height(P40)==16 && all(P40.Frame==40 & P40.SamplingRatio==.1));
assert(cfg.frame==40 && cfg.sr==.1 && isequal(cfg.grayLimits,[0 1]));
out=fullfile(cfg.outputRoot,'figures','visual','individual');
if isfolder(out) && ~isempty(dir(fullfile(out,'**','*.pdf')))
    backup=fullfile(cfg.outputRoot,'previous_runs', ...
        ['individual_' char(datetime('now','Format','yyyyMMdd_HHmmss_SSS'))]);
    copyfile(out,backup);
end
report=table();
for d=1:2
    dataset=cfg.datasets(d);
    target=fullfile(out,dataset); if ~isfolder(target), mkdir(target); end
    data=load(fullfile(cfg.dataRoot,'02_SR10逐帧与第40帧',dataset,'frame40.mat'));
    cube=load(fullfile(cfg.dataRoot,'03_重建视频',dataset,'SR10.mat'));
    assert(data.Frame==40 && data.SamplingRatio==.1 && cube.SamplingRatio==.1);
    assert(isequal(size(data.reference),[144 176]) && isequal(size(data.reconstruction),[144 176 8]));
    assert(isequal(data.reference,cube.reference(:,:,40)));
    [ok,order]=ismember(cfg.dataMethods,string(data.methods)); assert(all(ok) && numel(unique(order))==8);
    [ok,cubeOrder]=ismember(cfg.dataMethods,string(cube.methods)); assert(all(ok) && numel(unique(cubeOrder))==8);
    roi=cfg.roi.(dataset); inset=cfg.inset.(dataset);
    assert(isequal(size(roi),[1 4]) && isequal(size(inset),[1 4]));
    assert(all([roi inset]==round([roi inset])) && all([roi inset]>0));
    assert(roi(1)+roi(3)-1<=144 && roi(2)+roi(4)-1<=176);
    assert(inset(1)+inset(3)-1<=144 && inset(2)+inset(4)-1<=176);
    assert(isequal(inset(3:4),roi(3:4)*cfg.roiZoom));
    assert(144-(inset(1)+inset(3)-1)==4 && 176-(inset(2)+inset(4)-1)==4);
    assert(roi(1)+roi(3)-1<inset(1) || roi(2)+roi(4)-1<inset(2), ...
        'Inset hides the selected source region.');
    for k=1:9
        if k<=8
            I=data.reconstruction(:,:,order(k)); label=cfg.labels(k);
            assert(isequal(I,cube.reconstruction(:,:,40,cubeOrder(k))));
            r=P40(P40.Dataset==dataset & P40.Method==cfg.dataMethods(k),:);
            f=F(F.Dataset==dataset & F.Method==cfg.dataMethods(k) & F.Frame==40 & F.SamplingRatio==.1,:);
            assert(height(r)==1 && height(f)==1);
            assert(max(abs([r.PSNR-f.PSNR r.SSIM-f.SSIM]))<cfg.tolerance);
            assert(max(abs([r.PSNR-cube.framePSNR(40,cubeOrder(k)) ...
                r.SSIM-cube.frameSSIM(40,cubeOrder(k))]))<cfg.tolerance);
            PSNR=r.PSNR; SSIM=r.SSIM;
        else
            I=data.reference; label="Reference"; PSNR=NaN; SSIM=NaN;
        end
        assert(all(isfinite(I),'all'));
        gray=uint8(min(255,max(0,floor(I*256)))); % Uniform [0,1] display only.
        crop=gray(roi(1):roi(1)+roi(3)-1,roi(2):roi(2)+roi(4)-1);
        writeIndividualPDF(fullfile(target,label+".pdf"),gray,crop,roi,inset,cfg);
        writeIndividualPNG(fullfile(target,label+".png"),gray,crop,roi,inset,cfg);
        report=[report;table(dataset,label,PSNR,SSIM, ...
            string(mat2str(roi)),string(mat2str(inset)),cfg.roiZoom, ...
            'VariableNames',{'Dataset','Method','Frame40PSNR','Frame40SSIM','ROI_RowColHW','Inset_RowColHW','Zoom'})]; %#ok<AGROW>
    end
    clear cube data
end
writetable(report,fullfile(cfg.outputRoot,'preview','individual_visual_validation.csv'));
fprintf('INDIVIDUAL_VISUAL_VERIFIED: 18 PDFs + 18 PNGs; no labels; fixed per-video inset.\n');
end

function writeIndividualPNG(filename,gray,crop,roi,inset,cfg)
image=repmat(gray,1,1,3);
zoomed=repelem(crop,cfg.roiZoom,cfg.roiZoom);
image(inset(1):inset(1)+inset(3)-1,inset(2):inset(2)+inset(4)-1,:)=repmat(zoomed,1,1,3);
s=cfg.visualPreviewScale; image=repelem(image,s,s,1);
color=uint8(round(cfg.roiColor*255));
pen=max(1,round(cfg.visualFrameLineWidth/72*2.54/cfg.visualWidthCm*176*s));
for rect=[roi;inset]'
    rr=(rect(1)-1)*s+1; cc=(rect(2)-1)*s+1; hh=rect(3)*s; ww=rect(4)*s;
    for channel=1:3
        image(rr:rr+pen-1,cc:cc+ww-1,channel)=color(channel);
        image(rr+hh-pen:rr+hh-1,cc:cc+ww-1,channel)=color(channel);
        image(rr:rr+hh-1,cc:cc+pen-1,channel)=color(channel);
        image(rr:rr+hh-1,cc+ww-pen:cc+ww-1,channel)=color(channel);
    end
end
imwrite(image,filename);
end

function writeIndividualPDF(filename,gray,crop,roi,inset,cfg)
% Native grayscale XObjects + vector borders. No text/font objects.
W=cfg.visualWidthCm/2.54*72; H=W*144/176;
sx=W/176; sy=H/144;
insetPDF=[(inset(2)-1)*sx (144-inset(1)+1-inset(3))*sy inset(4)*sx inset(3)*sy];
roiPDF=[(roi(2)-1)*sx (144-roi(1)+1-roi(3))*sy roi(4)*sx roi(3)*sy];
pen=cfg.visualFrameLineWidth;
border=@(r) sprintf('q %.6f %.6f %.6f RG %.5f w %.6f %.6f %.6f %.6f re S Q\n', ...
    cfg.roiColor,pen,r(1)+pen/2,r(2)+pen/2,r(3)-pen,r(4)-pen);
content=[sprintf('q %.6f 0 0 %.6f 0 0 cm /Main Do Q\n',W,H) ...
    border(roiPDF) ...
    sprintf('q %.6f 0 0 %.6f %.6f %.6f cm /Inset Do Q\n',insetPDF(3:4),insetPDF(1:2)) ...
    border(insetPDF)];
fid=fopen(filename,'wb'); assert(fid>=0); cleanup=onCleanup(@() fclose(fid));
fwrite(fid,uint8(sprintf('%%PDF-1.4\n%% Native grayscale images with vector frames\n')),'uint8');
offsets=zeros(6,1);
obj(1,uint8('<< /Type /Catalog /Pages 2 0 R >>'));
obj(2,uint8('<< /Type /Pages /Kids [3 0 R] /Count 1 >>'));
obj(3,uint8(sprintf(['<< /Type /Page /Parent 2 0 R /MediaBox [0 0 %.6f %.6f] ' ...
    '/Resources << /XObject << /Main 5 0 R /Inset 6 0 R >> >> /Contents 4 0 R >>'],W,H)));
obj(4,[uint8(sprintf('<< /Length %d >>\nstream\n',numel(content))) uint8(content) uint8(sprintf('\nendstream'))]);
imageObj(5,gray); imageObj(6,crop);
xref=ftell(fid); fprintf(fid,'xref\n0 7\n0000000000 65535 f \n');
for i=1:6, fprintf(fid,'%010d 00000 n \n',offsets(i)); end
fprintf(fid,'trailer\n<< /Size 7 /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n',xref);
    function obj(index,body)
        offsets(index)=ftell(fid); fprintf(fid,'%d 0 obj\n',index);
        fwrite(fid,body,'uint8'); fprintf(fid,'\nendobj\n');
    end
    function imageObj(index,I)
        bytes=reshape(I.',1,[]);
        header=sprintf(['<< /Type /XObject /Subtype /Image /Width %d /Height %d ' ...
            '/ColorSpace /DeviceGray /BitsPerComponent 8 /Interpolate false /Length %d >>\nstream\n'],size(I,2),size(I,1),numel(bytes));
        obj(index,[uint8(header) bytes uint8(sprintf('\nendstream'))]);
    end
end
