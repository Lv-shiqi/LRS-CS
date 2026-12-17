function plot_hsi_visual(cfg)
% Individual band-93 PDFs contain images and frames only. No text.
for d=1:2
    dataset=cfg.datasets(d);n=cfg.spatialSizes(d);
    target=fullfile(cfg.outputRoot,'figures','visual','individual',dataset);
    if ~isfolder(target),mkdir(target);end
    ref=load(fullfile(cfg.dataRoot,'04_10%第93波段',dataset,'reference.mat'));
    assert(ref.BandIndex==cfg.band);
    roi=cfg.roi.(dataset);inset=cfg.inset.(dataset);
    assert(isequal(size(roi),[1 4]) && all(roi>0) && all(roi==round(roi)));
    assert(roi(1)+roi(3)-1<=n && roi(2)+roi(4)-1<=n);
    assert(isequal(inset(3:4),roi(3:4)*cfg.roiZoom));
    assert(n-(inset(1)+inset(3)-1)==4 && n-(inset(2)+inset(4)-1)==4);
    assert(roi(1)+roi(3)-1<inset(1) || roi(2)+roi(4)-1<inset(2));
    for k=1:9
        if k==9
            I=ref.reference;label="Reference";
        else
            data=load(fullfile(cfg.dataRoot,'04_10%第93波段',dataset,cfg.dataMethods(k)+".mat"));
            assert(data.BandIndex==cfg.band && data.SamplingRatio==cfg.sr);
            assert(string(data.Method)==cfg.dataMethods(k) && isequal(data.reference,ref.reference));
            I=data.X_rec;label=cfg.labels(k);
        end
        assert(isequal(size(I),[n n]) && all(isfinite(I),'all'));
        write_hsi_image(fullfile(target,label),I,roi,inset,cfg);
    end
end
end
