function metrics = run_cs_comparison(root, cube, task, dataset, rates, noiseLevels, maxIter, obsDir, outDir, includeTrimTIHT)
% Scope method paths and random state to this experiment.
originalPath = path;
originalRng = rng;
restorePath = onCleanup(@() path(originalPath));
restoreRng = onCleanup(@() rng(originalRng));

sharedMethodsRoot = fullfile(root,'competing_methods','shared');
if nargin < 10
    includeTrimTIHT = true;
end
addpath(fullfile(root,'TCTV'), fullfile(root,'lib','sampling'), ...
    fullfile(root,'lib','metrics'), fullfile(root,'lib','differences'), ...
    fullfile(root,'lib','tensor'), fullfile(sharedMethodsRoot,'TNN'), ...
    fullfile(sharedMethodsRoot,'RTCS'));
isVideo = task == "video";
if isVideo
    methodsRoot = fullfile(root,'competing_methods','video');
    addpath(fullfile(methodsRoot,'TV_DCT'), fullfile(methodsRoot,'MC_BCS_SPL'), ...
        fullfile(methodsRoot,'3DTV'));
    methods = ["TV-DCT","MC-BCS-SPL","3DTV","TNN","TCTV-DCT","TCTV-DFT"];
else
    methodsRoot = fullfile(root,'competing_methods','HSI');
    addpath(fullfile(methodsRoot,'SparCS'), fullfile(methodsRoot,'TVAL3'), ...
        fullfile(methodsRoot,'JTTV'));
    methods = ["SparCS","TVAL3","JTTV","TNN","TCTV-DCT","TCTV-DFT"];
end
methods(end+1) = "RTCS";
if includeTrimTIHT
    addpath(fullfile(sharedMethodsRoot,'TrimTIHT'));
    methods(end+1) = "TrimTIHT";
end

rng('default')
cube = Normalize(double(cube));
reference = cube;
if isVideo
    reference = cube(:,:,1:end-1);
end
[height,width,depth] = size(reference);
dim = [height,width,depth];

useShared = nargin >= 9;
if useShared
    assert(isequal(noiseLevels,0),'Shared observations require noiseStd = 0.');
    if isVideo
        assert(ismember(dataset,["Container","News"]),'Unsupported shared video dataset.');
        % Register the legacy MATLAB class before loading a saved operator.
        prototype = PermuteWHT_partitioned(4,1,0.5); %#ok<NASGU>
    else
        assert(task == "HSI" && dataset == "DCMall",'Unsupported shared HSI dataset.');
        addpath(obsDir);
    end
else
    outDir = fullfile(root,'results',char(task),char(dataset));
end
if ~isfolder(outDir)
    mkdir(outDir)
end
metrics = table();
csvFile = fullfile(outDir,sprintf('metrics_iter_%d.csv',maxIter));
for rate = rates
    if useShared
        if isVideo
            obsFile = sprintf('%s64_sr%02d.mat',lower(dataset),round(100*rate));
            obs = load(fullfile(obsDir,obsFile));
            assert(isa(obs.A,'PermuteWHT_partitioned') && obs.rate == rate && ...
                strcmp(obs.dataset,dataset) && isequal(obs.dim,dim) && ...
                isequal(obs.frameIndices,1:64) && obs.noiseStd == 0, ...
                'Shared video protocol mismatch.');
            % MC-BCS-SPL uses its own block sampler.
            rng(obs.seed,'twister');
        else
            obs = load_dcmall_observation(rate,root);
            assert(obs.m == depth*ceil(height*width*rate),'Unexpected DCMall measurement count.');
            rng(obs.seed,obs.rngAlgorithm);
        end
        assert(isequal(obs.reference,reference),'Shared reference mismatch at SR %g.',rate);
        A = obs.A;
        y = obs.y;
        assert(isequal(A*reference(:),y),'Invalid shared observations at SR %g.',rate);
        clear obs
    else
        A = PermuteWHT_partitioned(height*width,depth,rate);
        clean = A*reference(:);
    end
    for sigma = noiseLevels
        if ~useShared
            y = clean + sigma*randn(size(clean));
        end
        reconstructions = cell(size(methods));
        bandPSNR = zeros(depth,numel(methods));
        bandSSIM = zeros(depth,numel(methods));
        bandERGAS = NaN(depth,numel(methods));
        elapsed = zeros(size(methods));
        ergas = NaN(size(methods));
        for index = 1:numel(methods)
            method = methods(index);
            fprintf('%s | %s | SR %.3g%% | noise %.3g\n',dataset,method,100*rate,sigma);
            clock = tic;
            result = reconstruct(method,A,y,reference,cube,dim,rate,sigma,maxIter,isVideo);
            elapsed(index) = toc(clock);
            result = reshape(result,dim);
            reconstructions{index} = result;
            if isVideo
                [~,~,~,bandPSNR(:,index),bandSSIM(:,index)] = msqia(reference,result,false);
            else
                [~,~,ergas(index),bandPSNR(:,index),bandSSIM(:,index),bandERGAS(:,index)] = ...
                    msqia(reference,result);
            end
        end
        count = numel(methods);
        row = table(repmat(rate,count,1),repmat(sigma,count,1),methods(:), ...
            mean(bandPSNR,1)',mean(bandSSIM,1)',ergas(:),elapsed(:), ...
            'VariableNames',{'SamplingRatio','NoiseStd','Method','PSNR','SSIM','ERGAS','Seconds'});
        if isVideo
            row.ERGAS = [];
        end
        if useShared
            row.Dataset = repmat(dataset,count,1);
            row = movevars(row,'Dataset','Before','SamplingRatio');
            row = movevars(row,'NoiseStd','After','Seconds');
        end
        filename = sprintf('sr_%g_noise_%g_iter_%d.mat',rate,sigma,maxIter);
        save(fullfile(outDir,filename),'reference','reconstructions','methods', ...
            'bandPSNR','bandSSIM','bandERGAS','row','-v7.3');
        metrics = [metrics; row];
        if useShared
            writetable(metrics,csvFile);
        end
    end
end

if ~useShared
    writetable(metrics,csvFile);
end
end

function result = reconstruct(method,A,y,reference,cube,dim,rate,sigma,maxIter,isVideo)
opts.MaxIter = maxIter;
opts.tol = 1e-8;
opts.rho = 1.1;
opts.shift_dim = [1 3 2];
opts.transform = struct('L',@fft,'l',dim(2),'inverseL',@ifft);
signalScale = max(mean(abs(y)),eps);

switch method
    case "SparCS"
        rank = min(5,min(dim(1)*dim(2),dim(3)));
        sparsity = ceil(1e-3*prod(dim));
        [lowRank,sparsePart] = sparcs(y,rank,sparsity,A, ...
            [dim(1)*dim(2),dim(3)],'svds',5e-4,min(30,maxIter),1);
        result = lowRank + sparsePart;
    case "TVAL3"
        tvOpts = struct('mu',2^12,'beta',2^9,'tol',1e-6, ...
            'maxit',min(300,ceil(1.5*maxIter)),'TVnorm',1,'nonneg',false);
        result = TVAL3(A,y,dim(1)*dim(2),dim(3),tvOpts);
    case "JTTV"
        result = funHSI(A,y,dim,1e-4,[1e-3/signalScale 1 1e-3/signalScale],min(100,maxIter));
    case "TNN"
        opts.mu = 5e-3;
        if isVideo
            opts.mu = opts.mu/signalScale;
        end
        result = tcs_tnn(A,y,1,reference,opts);
    case "TCTV-DCT"
        opts.mu = 1e-3;
        opts.transform = struct('L',dctmtx(dim(2)),'l',1);
        result = tctv_cs(A,y,1e-2,reference,opts);
    case "TCTV-DFT"
        opts.mu = 1e-3;
        result = tctv_cs(A,y,1e-1,reference,opts);
    case "TV-DCT"
        opts.mu = 1e-3;
        result = tvdct(A,y,1e-2,reference,opts);
    case "MC-BCS-SPL"
        result = run_simple_GOP(cube,0.7,rate,sigma);
        result = result(:,:,1:dim(3));
    case "3DTV"
        opts.mu = 1e-2;
        result = vcs_3dtv(A,y,5e-5,reference,opts);
    case "RTCS"
        result = rtcs_cs(A,y,dim,MaxIter=maxIter);
    case "TrimTIHT"
        targetRank = min(dim,[16 16 6]);
        % The sampler includes one DC coefficient per slice. Large initial
        % DC residuals can otherwise cause trimming to remove all of them.
        trimFraction = min(0.05,0.25*dim(3)/numel(y));
        result = trimtiht_cs(A,y,dim,targetRank,TrimFraction=trimFraction,MaxIter=maxIter);
end
end
