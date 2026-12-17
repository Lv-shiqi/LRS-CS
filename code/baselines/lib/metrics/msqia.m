function [mpsnr,mssim,ergas,psnrvector,SSIMvector,bandERGAS]=msqia(imagery1, imagery2, includeERGAS)
% Evaluates the quality assessment indices for two HSIs.
%
% Syntax:
%   [mpsnr, mssim,ergas ] = MSIQA(imagery1, imagery2)
% Input:
%   imagery1 - the reference HSI data array
%   imagery2 - the target HSI data array
%   NOTE: MSI data array  is a M*N*K array for imagery with M*N spatial
%	pixels, K bands and DYNAMIC RANGE [0,1];
if nargin < 3
    includeERGAS = true;
end
[M,N,p]  = size(imagery1);
psnrvector=zeros(p,1);
for i=1:1:p
    J=255*imagery1(:,:,i);
    I=255*imagery2(:,:,i);
    psnrvector(i)=PSNR_c(J,I,M,N);
end 
mpsnr = mean(psnrvector);

SSIMvector=zeros(p,1);
for i=1:1:p
    J=255*imagery1(:,:,i);
    I=255*imagery2(:,:,i); 
    [ SSIMvector(i),~] = paper_ssim(J,I);
end
mssim=mean(SSIMvector);

ergas = NaN;
bandERGAS = NaN(p,1);
if nargout >= 3 && includeERGAS
    [ergas,bandERGAS] = ErrRelGlobAdimSyn(255*imagery1, 255*imagery2);
end