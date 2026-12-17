function [X, info] = rtcs_cs(A, y, dims, opts)
%RTCS_CS Three-way reconstruction from a linear sensing operator and its adjoint.
% Independent MATLAB implementation of Wang, Yu and Wang (AAAI 2026),
% Algorithm 1. DOI: 10.1609/aaai.v40i31.39862.
% A maps X(:) to y; A' maps measurement vectors back to voxel vectors.
arguments
    A
    y (:,1) double {mustBeReal,mustBeFinite,mustBeNonempty}
    dims (1,3) double {mustBePositive,mustBeInteger}
    opts.Lambda (1,1) double {mustBePositive,mustBeFinite} = 1e-2
    opts.Mu (1,1) double {mustBePositive,mustBeFinite} = 1e-3
    opts.Rho (1,1) double {mustBeGreaterThanOrEqual(opts.Rho,1),mustBeFinite} = 1.1
    opts.Alpha (1,3) double {mustBePositive,mustBeFinite} = [0.5 0.5 0.5]
    opts.LossScale (1,1) double {mustBePositive,mustBeFinite} = 0.5
    opts.RankScale (1,1) double {mustBePositive,mustBeFinite} = 0.5
    opts.MaxIter (1,1) double {mustBePositive,mustBeInteger} = 200
    opts.Tolerance (1,1) double {mustBeNonnegative,mustBeFinite} = 1e-8
    opts.PcgTolerance (1,1) double {mustBePositive,mustBeFinite} = 1e-4
    opts.PcgMaxIter (1,1) double {mustBePositive,mustBeInteger} = 100
end

At = A';
gradient = {@diff_1, @diff_2, @diff_3};
gradientAdjoint = {@diff_1T, @diff_2T, @diff_3T};
X = zeros(dims);
Z = {X, X, X};
dual = Z;
w = ones(size(y));
weights = repmat({ones(min(dims(1:2)),floor(dims(3)/2)+1)},1,3);
mu = opts.Mu;
change = zeros(opts.MaxIter,1);
pcgFlag = zeros(opts.MaxIter,1);

for iteration = 1:opts.MaxIter
    rhs = reshape(At*(w.*y),dims);
    for mode = 1:3
        rhs = rhs + gradientAdjoint{mode}(mu*Z{mode} + dual{mode});
    end
    [candidate, pcgFlag(iteration)] = pcg(@normalProduct,rhs(:), ...
        opts.PcgTolerance,opts.PcgMaxIter,[],[],X(:));
    nextX = reshape(candidate,dims);
    residual = y - A*candidate;

    for mode = 1:3
        difference = gradient{mode}(nextX);
        input = difference - dual{mode}/mu;
        threshold = opts.Lambda*opts.Alpha(mode)/mu;
        [Z{mode}, weights{mode}] = weightedTensorShrink(input,weights{mode}, ...
            threshold,opts.RankScale);
        dual{mode} = dual{mode} + mu*(Z{mode} - difference);
    end
    % Equation (25). The scale floor gives a well-defined zero-residual limit.
    tau = max(opts.LossScale*mean(abs(residual)),eps(max(1,max(abs(y)))));
    w = exp(-(residual./tau).^2);
    mu = min(opts.Rho*mu,1e6);
    change(iteration) = norm(nextX(:)-X(:))/max(norm(X(:)),1);
    X = nextX;
    if change(iteration) < opts.Tolerance
        break
    end
end

info = struct('Iterations',iteration,'RelativeChange',change(1:iteration), ...
    'PcgFlag',pcgFlag(1:iteration),'RelativeResidual',norm(residual)/max(norm(y),eps));

    function result = normalProduct(x)
        volume = reshape(x,dims);
        laplacian = gradientAdjoint{1}(gradient{1}(volume)) ...
            + gradientAdjoint{2}(gradient{2}(volume)) ...
            + gradientAdjoint{3}(gradient{3}(volume));
        result = At*(w.*(A*x)) + mu*laplacian(:);
    end
end

function [Z, nextWeights] = weightedTensorShrink(input, weights, threshold, rankScale)
% Equations (23)-(25) in the FFT domain. Parseval scaling cancels 1/n3.
depth = size(input,3);
spectrum = fft(input,[],3);
nextWeights = zeros(size(weights));
for frequency = 1:size(weights,2)
    [U,S,V] = svd(spectrum(:,:,frequency),'econ');
    singularValues = max(diag(S)-threshold*weights(:,frequency),0);
    spectrum(:,:,frequency) = (U.*singularValues.')*V';
    scale = max(rankScale*mean(singularValues),eps(max(1,max(singularValues))));
    nextWeights(:,frequency) = exp(-singularValues./scale);
    mirror = depth-frequency+2;
    if frequency > 1 && mirror ~= frequency
        spectrum(:,:,mirror) = conj(spectrum(:,:,frequency));
    end
end
Z = ifft(spectrum,[],3,'symmetric');
end
