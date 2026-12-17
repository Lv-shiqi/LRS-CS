function plot_video_sr(cfg,S)
% Plot only supplied sampling ratios; no fitting or synthetic samples.
metrics = ["PSNR","SSIM"];
for q = 1:2
    lim = metricLimits(S.(metrics(q)),q,0.04);
    for d = 1:2
        fig = figure('Visible','off','Color','w','Units','centimeters', ...
            'Position',[2 2 cfg.panelSize],'Renderer','painters');
        cleanup = onCleanup(@() close(fig));
        ax = axes(fig,'Units','centimeters','Position',cfg.axesPosition);
        hold(ax,'on');
        for k = 1:8
            rows = S.Dataset==cfg.datasets(d) & S.Method==cfg.dataMethods(k);
            rows = sortrows(S(rows,:),'SamplingRatio');
            plot(ax,100*rows.SamplingRatio,rows.(metrics(q)), ...
                'Color',cfg.colors(k,:),'LineStyle',cfg.lineStyles{k}, ...
                'Marker',cfg.markers{k},'MarkerSize',3.5, ...
                'MarkerFaceColor','w','LineWidth',cfg.lineWidths(k));
        end
        set(ax,'FontName',cfg.font,'FontSize',cfg.fontSize,'LineWidth',0.6, ...
            'Box','on','TickDir','out','XLim',[0.5 30.5],'XTick',[1 5 10 20 30], ...
            'YLim',lim,'XGrid','off','YGrid','on','GridColor',[.65 .65 .65], ...
            'GridAlpha',0.22,'Layer','top');
        xlabel(ax,'Sampling ratio (%)','FontSize',cfg.fontSize);
        if q==1, ylabel(ax,'PSNR (dB)'); else, ylabel(ax,'SSIM'); end
        name = sprintf('%s_SR_%s',cfg.datasets(d),metrics(q));
        exportPanel(fig,cfg,'sr',name);
        clear cleanup
    end
end
exportLegend(cfg,true,'Video_SR_Legend');
end

function lim = metricLimits(values,q,pad)
if q==1
    step=5; margin=max(0.5,range(values)*pad);
    lim=[floor((min(values)-margin)/step)*step ceil((max(values)+margin)/step)*step];
else
    step=.05; margin=max(.005,range(values)*pad);
    % Leave headroom above 1 when necessary so high-SSIM markers are not cut.
    lim=[max(0,floor((min(values)-margin)/step)*step) min(1.05,ceil((max(values)+margin)/step)*step)];
end
end

function exportPanel(fig,cfg,folder,name)
set(fig,'PaperUnits','centimeters','PaperSize',cfg.panelSize, ...
    'PaperPosition',[0 0 cfg.panelSize],'PaperPositionMode','manual','InvertHardcopy','off');
print(fig,fullfile(cfg.outputRoot,'figures',folder,[name '.pdf']),'-dpdf','-painters');
print(fig,fullfile(cfg.outputRoot,'preview',[name '.png']),'-dpng',sprintf('-r%d',cfg.pngDpi));
end

function exportLegend(cfg,markers,name)
fig=figure('Visible','off','Color','w','Units','centimeters', ...
    'Position',[2 2 cfg.legendSize],'Renderer','painters');
cleanup=onCleanup(@() close(fig));
ax=axes(fig,'Position',[0 0 1 1],'XLim',[0 1],'YLim',[0 1],'Visible','off');
hold(ax,'on');
for k=1:8
    col=mod(k-1,4); row=floor((k-1)/4);
    x=.012+.25*col; y=.75-.48*row;
    line(ax,[x x+.050],[y y],'Color',cfg.colors(k,:), ...
        'LineStyle',cfg.lineStyles{k},'LineWidth',cfg.lineWidths(k));
    if markers
        line(ax,x+.025,y,'Color',cfg.colors(k,:),'LineStyle','none', ...
            'Marker',cfg.markers{k},'MarkerSize',3.5,'MarkerFaceColor','w');
    end
    text(ax,x+.060,y,cfg.labels(k),'FontName',cfg.font,'FontSize',8, ...
        'VerticalAlignment','middle','Interpreter','none');
end
set(fig,'PaperUnits','centimeters','PaperSize',cfg.legendSize, ...
    'PaperPosition',[0 0 cfg.legendSize],'PaperPositionMode','manual','InvertHardcopy','off');
print(fig,fullfile(cfg.outputRoot,'figures','legends',[name '.pdf']),'-dpdf','-painters');
print(fig,fullfile(cfg.outputRoot,'preview',[name '.png']),'-dpng',sprintf('-r%d',cfg.pngDpi));
end
