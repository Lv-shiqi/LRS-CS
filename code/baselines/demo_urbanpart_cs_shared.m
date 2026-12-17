function [metrics,outDir] = demo_urbanpart_cs_shared(rates,maxIter,outputRoot)
% Run all seven HSI baselines on the fixed Urbanpart observations.
% demo_urbanpart_cs_shared                       % five rates, default limits
% [metrics,outDir] = demo_urbanpart_cs_shared(0.05,1); % short 5% check
arguments
    rates (1,:) double {mustBeNonempty,mustBeMember(rates,[0.01 0.05 0.10 0.20 0.30])} = [0.01 0.05 0.10 0.20 0.30]
    maxIter (1,1) double {mustBePositive,mustBeInteger,mustBeFinite} = 200
    outputRoot (1,1) string = ""
end
assert(numel(unique(rates)) == numel(rates),'Specify each rate only once.');
root = fileparts(mfilename('fullpath'));
obsDir = fullfile(fileparts(fileparts(root)),'data','hsi_shared_observations','Urbanpart');
files = ["load_urbanpart_observation.m", "urbanpart_sr" + string(100*rates) + ".mat"];
missing = files(~isfile(fullfile(obsDir,files)));
if ~isempty(missing)
    error('Urbanpart:MissingObservations','Missing in %s: %s',obsDir,strjoin(missing,', '));
end
fprintf('Urbanpart observations: %s\n',obsDir);
oldPath = path;
oldRng = rng;
restorePath = onCleanup(@() path(oldPath));
restoreRng = onCleanup(@() rng(oldRng));
hsi = fullfile(root,'competing_methods','HSI');
shared = fullfile(root,'competing_methods','shared');
lib = fullfile(root,'lib');
addpath(obsDir,fullfile(root,'TCTV'),fullfile(lib,'sampling'), ...
    fullfile(lib,'differences'),fullfile(lib,'metrics'),fullfile(lib,'tensor'), ...
    fullfile(hsi,'SparCS'),fullfile(hsi,'TVAL3'),fullfile(hsi,'JTTV'), ...
    fullfile(shared,'TNN'),fullfile(shared,'RTCS'));

if outputRoot == ""
    outputRoot = fullfile(fileparts(root),'baseline_results','Urbanpart');
end
if ~isfolder(outputRoot), mkdir(outputRoot); end
[~,id] = fileparts(tempname(outputRoot));
outDir = fullfile(outputRoot,sprintf('iter_%d_%s',maxIter,id));
mkdir(outDir);
fprintf('Urbanpart results: %s\n',outDir);
methods = ["SparCS","TVAL3","JTTV","TNN","TCTV-DCT","TCTV-DFT","RTCS"];
count = numel(methods);
metrics = table();
for rate = rates
    obs = load_urbanpart_observation(rate,root);
    A = obs.A;
    y = obs.y;
    reference = obs.Xref;
    dim = obs.dim;
    seed = obs.seed;
    measurementCount = obs.m;
    assert(measurementCount == dim(3)*ceil(prod(dim(1:2))*rate) && ...
        isequal(A*reference(:),y),'Invalid shared observation at SR %g.',rate);
    rng(seed,obs.rngAlgorithm);
    clear obs

    reconstructions = cell(1,count);
    bandPSNR = zeros(dim(3),count);
    bandSSIM = zeros(dim(3),count);
    bandERGAS = zeros(dim(3),count);
    ergas = zeros(count,1);
    seconds = zeros(count,1);
    iterations = zeros(count,1);
    for k = 1:count
        fprintf('Urbanpart | SR %g%% | %s\n',100*rate,methods(k));
        timer = tic;
        [result,iterations(k)] = reconstructHSI(methods(k),A,y,reference,dim,maxIter);
        seconds(k) = toc(timer);
        fprintf('%s finished after %d iterations.\n',methods(k),iterations(k));
        result = reshape(result,dim);
        reconstructions{k} = result;
        [~,~,ergas(k),bandPSNR(:,k),bandSSIM(:,k),bandERGAS(:,k)] = msqia(reference,result);
    end
    row = table(repmat("Urbanpart",count,1),repmat(rate,count,1),methods(:), ...
        mean(bandPSNR,1)',mean(bandSSIM,1)',ergas,seconds,zeros(count,1), ...
        repmat(seed,count,1),repmat(measurementCount,count,1),iterations, ...
        'VariableNames',{'Dataset','SamplingRatio','Method','PSNR','SSIM','ERGAS', ...
        'Seconds','NoiseStd','Seed','MeasurementCount','Iterations'});
    filename = sprintf('sr_%g_noise_0_iter_%d.mat',rate,maxIter);
    save(fullfile(outDir,filename),'reference','reconstructions','methods', ...
        'bandPSNR','bandSSIM','bandERGAS','row','-v7.3');
    metrics = [metrics; row];
    writetable(metrics,fullfile(outDir,sprintf('metrics_iter_%d.csv',maxIter)));
    clear result reconstructions
end
end

function [result,iterations] = reconstructHSI(method,A,y,reference,dim,maxIter)
% Keep each solver's parameters consistent with the project's HSI demo.
opts.MaxIter = maxIter;
opts.tol = 1e-8;
opts.StopOnConvergence = true;
opts.rho = 1.1;
opts.shift_dim = [1 3 2];
opts.transform = struct('L',@fft,'l',dim(2),'inverseL',@ifft);
switch method
    case "SparCS"
        rank = min(5,min(prod(dim(1:2)),dim(3)));
        sparsity = ceil(1e-3*prod(dim));
        [lowRank,sparsePart,~,iterations] = sparcs(y,rank,sparsity,A,[prod(dim(1:2)),dim(3)], ...
            'svds',5e-4,min(30,maxIter),1);
        result = lowRank + sparsePart;
    case "TVAL3"
        tvOpts = struct('mu',2^12,'beta',2^9,'tol',1e-6, ...
            'maxit',min(300,maxIter),'TVnorm',1,'nonneg',false);
        [result,info] = TVAL3(A,y,prod(dim(1:2)),dim(3),tvOpts);
        iterations = numel(info.res);
    case "JTTV"
        scale = max(mean(abs(y)),eps);
        [result,iterations] = funHSI(A,y,dim,1e-4,[1e-3/scale 1 1e-3/scale],min(100,maxIter),1e-6);
    case "TNN"
        opts.mu = 5e-3;
        [result,~,iterations] = tcs_tnn(A,y,1,reference,opts);
    case "TCTV-DCT"
        opts.mu = 1e-3;
        opts.transform = struct('L',dctmtx(dim(2)),'l',1);
        [result,~,~,iterations] = tctv_cs(A,y,1e-2,reference,opts);
    case "TCTV-DFT"
        opts.mu = 1e-3;
        [result,~,~,iterations] = tctv_cs(A,y,1e-1,reference,opts);
    case "RTCS"
        [result,info] = rtcs_cs(A,y,dim,MaxIter=maxIter);
        iterations = info.Iterations;
end
end
