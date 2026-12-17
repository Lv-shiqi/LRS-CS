function [metrics, outDir] = demo_tctv_cs_video_shared(rates, maxIter, outputRoot)
% Container 前 64 帧，无噪声。直接运行即可比较五个采样率、八种方法。
% 只运行 5%： [metrics, outDir] = demo_tctv_cs_video_shared(0.05);
arguments
    rates (1,:) double {mustBeNonempty,mustBeMember(rates,[0.01 0.05 0.10 0.20 0.30])} = [0.01 0.05 0.10 0.20 0.30]
    maxIter (1,1) double {mustBeInteger,mustBePositive,mustBeFinite} = 200
    outputRoot (1,1) string = ""
end
assert(numel(unique(rates)) == numel(rates),'Each sampling ratio must occur only once.');
root = fileparts(mfilename('fullpath'));
workspace = fullfile(fileparts(fileparts(root)),'data');
obsDir = fullfile(workspace,'video_shared_observations','Container_64f');
source = load(fullfile(workspace,'source','video','container.mat'),'container');
% 第 65 帧仅用于 MC-BCS-SPL 的最后一组参考帧。
cube = source.container(:,:,1:65);
if outputRoot == ""
    outputRoot = fullfile(workspace,'baseline_results','Container_64f');
end
if ~isfolder(outputRoot)
    mkdir(outputRoot);
end
[~,id] = fileparts(tempname(outputRoot));
outDir = fullfile(outputRoot,sprintf('iter_%d_%s',maxIter,id));
fprintf('Output directory: %s\n',outDir);
metrics = run_cs_comparison(root,cube,"video","Container",rates,0,maxIter,obsDir,outDir);
end
