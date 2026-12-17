function build_mex(includeMC)
% A configured C/C++ compiler is needed: mex -setup C++ / mex -setup C.
if nargin==0,includeMC=false;end
root=setup_lrs_cs;
folder=fullfile(root,'code','baselines','lib','sampling');
mex('-O','-outdir',folder,fullfile(folder,'fdWHtrans.cpp'));
if includeMC
 folder=fullfile(root,'code','baselines','competing_methods','video','MC_BCS_SPL');
 mex('-O',['-I' fullfile(folder,'memc_mex')],'-outdir',folder,fullfile(folder,'memc_mex','memc.c'));
end
fprintf('MEX build completed for %s.\n',mexext);
end
