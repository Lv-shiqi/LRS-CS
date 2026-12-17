function [row,X_rec]=run_lrs_example(dataset,rate,maxIter)
% Runnable example with original demo defaults; not the final tuned paper runs.
arguments
 dataset (1,1) string {mustBeMember(dataset,["Container","News","DCMall","Urbanpart"])}="News"
 rate (1,1) double {mustBeMember(rate,[.01 .05 .1 .2 .3])}=.1
 maxIter (1,1) double {mustBeInteger,mustBePositive}=200
end
oldpath=path;oldrng=rng;cleanup=onCleanup(@() restore(oldpath,oldrng));
root=setup_lrs_cs;obs=load_release_observation(dataset,rate);
% Algorithm defaults preserved from the supplied demos, not paper tuning tables.
lambda=.073;
opts=struct('dim',obs.dim,'MaxIter',maxIter,'eta',.0063,'tol',1e-6, ...
 'mu',1e-3,'rho',1.1,'mu_max',1e8,'shift_dim',[1 3 2], ...
 'pcg_tol',1e-4,'pcg_maxit',1000);
opts.transform=struct('L',@fft,'l',obs.dim(2),'inverseL',@ifft);
start=tic;X_rec=lrs_tctv_cs(obs.A,obs.y,lambda,opts);seconds=toc(start);
assert(isequal(size(X_rec),obs.dim)&&isreal(X_rec)&&all(isfinite(X_rec(:))));
isHSI=ismember(dataset,["DCMall","Urbanpart"]);
[PSNR,SSIM,ERGAS,bandPSNR,bandSSIM,bandERGAS]=msqia(obs.reference,X_rec,isHSI);
row=table(dataset,rate,maxIter,PSNR,SSIM,ERGAS,seconds, ...
 'VariableNames',{'Dataset','SamplingRatio','MaxIter','PSNR','SSIM','ERGAS','Seconds'});
out=fullfile(root,'outputs','lrs');if ~isfolder(out),mkdir(out);end
runFolder=tempname(out);mkdir(runFolder);
reference=obs.reference;
save(fullfile(runFolder,'reconstruction.mat'),'reference','X_rec','row', ...
 'bandPSNR','bandSSIM','bandERGAS','-v7.3');
writetable(row,fullfile(runFolder,'metrics.csv'));disp(row);fprintf('Saved: %s\n',runFolder);
end
function restore(p,r)
path(p);rng(r);
end
