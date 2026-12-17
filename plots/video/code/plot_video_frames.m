function plot_video_frames(cfg,F)
% Preserve every supplied frame; no filtering, interpolation or smoothing.
metrics=["PSNR","SSIM"];
for q=1:2
    values=F.(metrics(q));
    if q==1
        lim=[floor((min(values)-.4)/2)*2 ceil((max(values)+.4)/2)*2];
    else
        lim=[max(0,floor((min(values)-.005)/.02)*.02) min(1,ceil((max(values)+.005)/.02)*.02)];
    end
    for d=1:2
        fig=figure('Visible','off','Color','w','Units','centimeters', ...
            'Position',[2 2 cfg.panelSize],'Renderer','painters');
        cleanup=onCleanup(@() close(fig));
        ax=axes(fig,'Units','centimeters','Position',cfg.axesPosition);
        hold(ax,'on');
        for k=1:8
            rows=F.Dataset==cfg.datasets(d) & F.Method==cfg.dataMethods(k);
            data=sortrows(F(rows,:),'Frame');
            plot(ax,data.Frame,data.(metrics(q)),'Color',cfg.colors(k,:), ...
                'LineStyle',cfg.lineStyles{k},'LineWidth',cfg.lineWidths(k));
        end
        set(ax,'FontName',cfg.font,'FontSize',cfg.fontSize,'LineWidth',.6, ...
            'Box','on','TickDir','out','XLim',[1 64],'XTick',[1 16 32 48 64], ...
            'YLim',lim,'XGrid','off','YGrid','on','GridColor',[.65 .65 .65], ...
            'GridAlpha',.22,'Layer','top');
        xlabel(ax,'Frame index','FontSize',cfg.fontSize);
        if q==1, ylabel(ax,'PSNR (dB)'); else, ylabel(ax,'SSIM'); end
        name=sprintf('%s_Frame_%s',cfg.datasets(d),metrics(q));
        set(fig,'PaperUnits','centimeters','PaperSize',cfg.panelSize, ...
            'PaperPosition',[0 0 cfg.panelSize],'PaperPositionMode','manual','InvertHardcopy','off');
        print(fig,fullfile(cfg.outputRoot,'figures','frames',[name '.pdf']),'-dpdf','-painters');
        print(fig,fullfile(cfg.outputRoot,'preview',[name '.png']),'-dpng',sprintf('-r%d',cfg.pngDpi));
        clear cleanup
    end
end
% Two compact rows, in the same row-major order as the sampling-ratio legend.
fig=figure('Visible','off','Color','w','Units','centimeters', ...
    'Position',[2 2 cfg.legendSize],'Renderer','painters');
cleanup=onCleanup(@() close(fig));
ax=axes(fig,'Position',[0 0 1 1],'Visible','off','XLim',[0 1],'YLim',[0 1]);
hold(ax,'on');
for k=1:8
    x=.012+.25*mod(k-1,4); y=.75-.48*floor((k-1)/4);
    line(ax,[x x+.050],[y y],'Color',cfg.colors(k,:), ...
        'LineStyle',cfg.lineStyles{k},'LineWidth',cfg.lineWidths(k));
    text(ax,x+.060,y,cfg.labels(k),'FontName',cfg.font,'FontSize',8, ...
        'VerticalAlignment','middle','Interpreter','none');
end
set(fig,'PaperUnits','centimeters','PaperSize',cfg.legendSize, ...
    'PaperPosition',[0 0 cfg.legendSize],'PaperPositionMode','manual','InvertHardcopy','off');
print(fig,fullfile(cfg.outputRoot,'figures','legends','Video_Frames_Legend.pdf'),'-dpdf','-painters');
print(fig,fullfile(cfg.outputRoot,'preview','Video_Frames_Legend.png'),'-dpng',sprintf('-r%d',cfg.pngDpi));
end
