function [metrics, outDir] = demo_news_64f_shared(rates, maxIter, outputRoot)
% News 前 64 帧，五档共享观测，七种基线。直接运行即可开始实验。
% 仅运行 10% 时使用 demo_news_64f_shared(0.10)。
arguments
    rates (1,:) double {mustBeNonempty,mustBeMember(rates,[0.01 0.05 0.10 0.20 0.30])} = [0.01 0.05 0.10 0.20 0.30]
    maxIter (1,1) double {mustBeInteger,mustBePositive,mustBeFinite} = 200
    outputRoot (1,1) string = ""
end
assert(numel(unique(rates)) == numel(rates),'Each sampling ratio must occur only once.');
root = fileparts(mfilename('fullpath'));
workspace = fullfile(fileparts(fileparts(root)),'data');
obsDir = fullfile(workspace,'video_shared_observations','News_64f');
source = load(fullfile(workspace,'source','video','News.mat'),'video10');
% 第 65 帧只用于 MC-BCS-SPL 的最后一组参考帧。
cube = source.video10(:,:,1:65);
if outputRoot == ""
    outputRoot = fullfile(workspace,'baseline_results','News_64f');
end
if ~isfolder(outputRoot)
    mkdir(outputRoot);
end
[~,id] = fileparts(tempname(outputRoot));
outDir = fullfile(outputRoot,sprintf('iter_%d_%s',maxIter,id));
fprintf('News results: %s\n',outDir);
includeTrimTIHT = false;
metrics = run_cs_comparison(root,cube,"video","News",rates,0,maxIter,obsDir,outDir,includeTrimTIHT);
end
