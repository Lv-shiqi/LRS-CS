function X_rec = lrs_tctv_cs(A, y, lambda, opts)
%% Problem formulation
% min_X  1/2||A(X)-y||^2
%      + lambda*sum_i(||L_i||_* + eta*||S_i||_1)
% s.t. D_i(X) = L_i + S_i, i=1,2,3
%% Initialization
dim = opts.dim;
mu = opts.mu;
rho = opts.rho;
mu_max = opts.mu_max;
MaxIter = opts.MaxIter;
tol = opts.tol;
shift_dim = opts.shift_dim;
transform = opts.transform;
eta = opts.eta;
force_S_zero = isfield(opts,'force_S_zero') && opts.force_S_zero;
% PCG parameters
if isfield(opts,'pcg_tol');pcg_tol = opts.pcg_tol; else pcg_tol = 1e-6;end
if isfield(opts,'pcg_maxit'); pcg_maxit = opts.pcg_maxit; else pcg_maxit = 1000;end
% Ground truth for quality evaluation
has_gt = isfield(opts,'X') && ~isempty(opts.X);
if has_gt
    X_true = opts.X;
end
X0 = zeros(dim);
L1 = zeros(dim); L2 = zeros(dim); L3 = zeros(dim);
S1 = zeros(dim); S2 = zeros(dim); S3 = zeros(dim);
Dual1 = zeros(dim);
Dual2 = zeros(dim);
Dual3 = zeros(dim);
X1 = X0;
%% Main loop
for iter = 1:MaxIter
    iter_tic = tic;
    %% 1. Update X
    df1 = diff_1T(L1 + S1 + Dual1/mu);
    df2 = diff_2T(L2 + S2 + Dual2/mu);
    df3 = diff_3T(L3 + S3 + Dual3/mu);
    df = df1 + df2 + df3;
    rhs = A'*y + mu*df(:);
    clear df1 df2 df3 df
    [x, pcg_flag, pcg_relres, pcg_iter] = lrs_tctv_pcg(X0(:), A, rhs(:), mu, dim, pcg_tol, pcg_maxit);
    if pcg_flag ~= 0
    fprintf(['Warning: PCG not fully converged at ADMM iter %d, ' ...
             'flag=%d, relres=%.3e, PCG iter=%d\n'], ...
             iter, pcg_flag, pcg_relres, pcg_iter);
end
    X1 = reshape(x, dim);
    clear x rhs
    %% Calculate gradients
    G1 = diff_1(X1);
    G2 = diff_2(X1);
    G3 = diff_3(X1);
    %% 2. Update low-rank variables
    L1 = prox_tnn(permute(G1-S1-Dual1/mu,shift_dim), ...
                  lambda/mu,transform);
    L2 = prox_tnn(permute(G2-S2-Dual2/mu,shift_dim), ...
                  lambda/mu,transform);
    L3 = prox_tnn(permute(G3-S3-Dual3/mu,shift_dim), ...
                  lambda/mu,transform);
    L1 = ipermute(L1,shift_dim);
    L2 = ipermute(L2,shift_dim);
    L3 = ipermute(L3,shift_dim);
    %% 3. Update sparse variables
    % When fixed, S1, S2 and S3 retain their zero initialization.
    if ~force_S_zero
        V1 = G1-L1-Dual1/mu;
        V2 = G2-L2-Dual2/mu;
        V3 = G3-L3-Dual3/mu;
        S1 = sign(V1).*max(abs(V1)-lambda*eta/mu,0);
        S2 = sign(V2).*max(abs(V2)-lambda*eta/mu,0);
        S3 = sign(V3).*max(abs(V3)-lambda*eta/mu,0);
    end
    clear V1 V2 V3
    %% 4. Update dual variables
    R1 = L1+S1-G1;
    R2 = L2+S2-G2;
    R3 = L3+S3-G3;
    Dual1 = Dual1 + mu*R1;
    Dual2 = Dual2 + mu*R2;
    Dual3 = Dual3 + mu*R3;
%% Calculate errors

% Relative error of reconstructed tensor
relerr = min(norm(X0(:)-X1(:),'fro') / ...
             max(norm(X0(:),'fro'),1),1);

% Absolute gradient decomposition residual
grad_res = sqrt(norm(R1(:))^2 + norm(R2(:))^2 + norm(R3(:))^2);
% Gradient norm
grad_norm = sqrt(norm(G1(:))^2 + norm(G2(:))^2 + norm(G3(:))^2);
% Relative gradient decomposition residual
rel_grad = grad_res / max(grad_norm,1);
clear G1 G2 G3 R1 R2 R3
% Reconstruction quality (only when ground truth is available)
if has_gt
    [psnr_val, ssim_val] = msqia(X_true,X1);
end
% Iteration time
iter_time = toc(iter_tic);
%% Display iteration information
if has_gt
    fprintf('Iter = %d, mu = %.3f, RelErr = %.6f, PSNR = %.4f, SSIM = %.4f\n', ...
        iter, mu, relerr, psnr_val, ssim_val);
else
    fprintf('Iter = %d, mu = %.3f, RelErr = %.6f\n', ...
        iter, mu, relerr);
end
    %% Stopping criterion
    if relerr <= tol
        fprintf('ADMM converged.\n');
        break;
    end
    %% Update initial guess for next PCG
    X0 = X1;
    %% Update penalty parameter
    mu = min(mu * rho, mu_max);
end
%% Output
X_rec = X1;
end