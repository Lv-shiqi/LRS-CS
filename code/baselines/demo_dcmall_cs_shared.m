function [metrics,outDir] = demo_dcmall_cs_shared(rates,maxIter,outputRoot)
% Compare eight baselines on the fixed, noiseless DCMall observations.
% demo_dcmall_cs_shared                     % all six rates
% [metrics,outDir] = demo_dcmall_cs_shared(0.10);  % 10% only, all 160 bands
arguments
    rates (1,:) double {mustBeNonempty,mustBeMember(rates,[0.005 0.01 0.05 0.10 0.20 0.30])} = [0.005 0.01 0.05 0.10 0.20 0.30]
    maxIter (1,1) double {mustBePositive,mustBeInteger,mustBeFinite} = 200
    outputRoot (1,1) string = ""
end
assert(numel(unique(rates)) == numel(rates),'Specify each sampling ratio only once.');
root = fileparts(mfilename('fullpath'));
workspace = fullfile(fileparts(fileparts(root)),'data');
obsDir = fullfile(workspace,'hsi_shared_observations','DCMall');
assert(isfile(fullfile(obsDir,'load_dcmall_observation.m')),'Missing observation loader in %s.',obsDir);
source = load(fullfile(workspace,'source','HSI','pure_DCmall.mat'),'Ori_H');
assert(isequal(size(source.Ori_H),[200 200 160]),'Unexpected DCMall dimensions.');
if outputRoot == ""
    outputRoot = fullfile(workspace,'baseline_results','DCMall');
end
if ~isfolder(outputRoot), mkdir(outputRoot); end
[~,id] = fileparts(tempname(outputRoot));
outDir = fullfile(outputRoot,sprintf('iter_%d_%s',maxIter,id));
fprintf('DCMall results: %s\n',outDir);
metrics = run_cs_comparison(root,source.Ori_H,"HSI","DCMall",rates,0,maxIter,obsDir,outDir,false);
end
