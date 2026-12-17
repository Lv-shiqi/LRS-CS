function plot_hsi_bands(cfg,B)
metrics=["PSNR","SSIM","ERGAS"];
for q=1:3
    v=B.(metrics(q));
    if q==1
        lim=[floor((min(v)-1)/5)*5 ceil((max(v)+1)/5)*5];
    elseif q==2
        lim=[max(0,floor((min(v)-.015)/.05)*.05) min(1.05,ceil((max(v)+.015)/.05)*.05)];
    else
        lim=[0 ceil(max(v)*1.04/50)*50];
    end
    for d=1:2
        fig=figure('Visible','off','Color','w','Units','centimeters','Position',[2 2 cfg.panelSize],'Renderer','painters');
        cleanup=onCleanup(@() close(fig));
        ax=axes(fig,'Units','centimeters','Position',cfg.axesPosition);hold(ax,'on');
        for k=1:8
            T=sortrows(B(B.Dataset==cfg.datasets(d) & B.Method==cfg.dataMethods(k),:),'Band');
            plot(ax,T.Band,T.(metrics(q)),'Color',cfg.colors(k,:), ...
                'LineStyle',cfg.lineStyles{k},'LineWidth',cfg.lineWidths(k));
        end
        set(ax,'FontName',cfg.font,'FontSize',cfg.fontSize,'LineWidth',.6,'Box','on', ...
            'TickDir','out','XLim',[1 cfg.bandCounts(d)],'XTick',[1 40 80 120 cfg.bandCounts(d)], ...
            'YLim',lim,'XGrid','off','YGrid','on','GridColor',[.65 .65 .65],'GridAlpha',.22,'Layer','top');
        xlabel(ax,'Band index');
        if q==1, ylabel(ax,'PSNR (dB)');else,ylabel(ax,metrics(q));end
        name=sprintf('%s_Band_%s_SR10',cfg.datasets(d),metrics(q));
        set(fig,'PaperUnits','centimeters','PaperSize',cfg.panelSize, ...
            'PaperPosition',[0 0 cfg.panelSize],'PaperPositionMode','manual','InvertHardcopy','off');
        print(fig,fullfile(cfg.outputRoot,'figures','bands',name+".pdf"),'-dpdf','-painters');
        print(fig,fullfile(cfg.outputRoot,'preview',name+".png"),'-dpng',sprintf('-r%d',cfg.pngDpi));
        clear cleanup
    end
end
fig=figure('Visible','off','Color','w','Units','centimeters','Position',[2 2 cfg.legendSize],'Renderer','painters');
cleanup=onCleanup(@() close(fig));
ax=axes(fig,'Position',[0 0 1 1],'XLim',[0 1],'YLim',[0 1],'Visible','off');hold(ax,'on');
for k=1:8
    x=.012+.25*mod(k-1,4);y=.75-.48*floor((k-1)/4);
    line(ax,[x x+.05],[y y],'Color',cfg.colors(k,:),'LineStyle',cfg.lineStyles{k},'LineWidth',cfg.lineWidths(k));
    text(ax,x+.06,y,cfg.labels(k),'FontName',cfg.font,'FontSize',8,'VerticalAlignment','middle','Interpreter','none');
end
set(fig,'PaperUnits','centimeters','PaperSize',cfg.legendSize,'PaperPosition',[0 0 cfg.legendSize], ...
    'PaperPositionMode','manual','InvertHardcopy','off');
print(fig,fullfile(cfg.outputRoot,'figures','legends','HSI_Bands_Legend.pdf'),'-dpdf','-painters');
print(fig,fullfile(cfg.outputRoot,'preview','HSI_Bands_Legend.png'),'-dpng',sprintf('-r%d',cfg.pngDpi));
end
