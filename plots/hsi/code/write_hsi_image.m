function write_hsi_image(stem,I,roi,inset,cfg)
% Native spatial pixels, fixed [0,1] display, vector border, nearest-neighbor inset.
gray=uint8(min(255,max(0,floor(I*256))));
crop=gray(roi(1):roi(1)+roi(3)-1,roi(2):roi(2)+roi(4)-1);
writeIndividualPDF(stem+".pdf",gray,crop,roi,inset,cfg);
writeIndividualPNG(stem+".png",gray,crop,roi,inset,cfg);
end

function writeIndividualPNG(filename,gray,crop,roi,inset,cfg)
image=repmat(gray,1,1,3);
zoomed=repelem(crop,cfg.roiZoom,cfg.roiZoom);
image(inset(1):inset(1)+inset(3)-1,inset(2):inset(2)+inset(4)-1,:)=repmat(zoomed,1,1,3);
s=cfg.previewScale; image=repelem(image,s,s,1);
color=uint8(round(cfg.roiColor*255));
pen=max(1,round(cfg.frameWidth/72*2.54/cfg.visualWidthCm*size(gray,2)*s));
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
W=cfg.visualWidthCm/2.54*72; nrows=size(gray,1);ncols=size(gray,2);H=W*nrows/ncols;
sx=W/ncols; sy=H/nrows;
insetPDF=[(inset(2)-1)*sx (nrows-inset(1)+1-inset(3))*sy inset(4)*sx inset(3)*sy];
roiPDF=[(roi(2)-1)*sx (nrows-roi(1)+1-roi(3))*sy roi(4)*sx roi(3)*sy];
pen=cfg.frameWidth;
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
