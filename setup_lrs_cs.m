function root=setup_lrs_cs
% Run from any directory. Avoid genpath(root), which can shadow dependencies.
root=fileparts(mfilename('fullpath'));
b=fullfile(root,'code','baselines');
addpath(root,fullfile(root,'code','lrs'),fullfile(b,'lib','sampling'), ...
 fullfile(b,'lib','differences'),fullfile(b,'lib','tensor'),fullfile(b,'lib','metrics'));
assert(strcmp(which('lrs_tctv_cs'),fullfile(root,'code','lrs','lrs_tctv_cs.m')));
assert(strcmp(which('msqia'),fullfile(b,'lib','metrics','msqia.m')));
fprintf('LRS-CS root: %s\n',root);
end
