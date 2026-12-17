function [X_rec, time] = tcs_tnn(A, y, lambda, X, opts)
%% Problem formulation
%  min  1/2 || A x - y||^2 + lambda1 * ||x||_{*L
%  A: a cell of length m used to present the measurement
%  y: observed signal
%  lambda: penalty parameters for tensor nuclear norm and tv norm
%  X: true image
%% 主程序
% 初始化参数
% n1 = dim(1);n2 = dim(2);
dim = size(X);
n = prod(dim);
X0 = zeros(dim);
Z = X0;
DualZ = Z;
mu = opts.mu;
rho = opts.rho;
transform = opts.transform;
MaxIter = opts.MaxIter;
tol = opts.tol;
time = zeros(MaxIter,1);
shift_dim = opts.shift_dim;
% 主循环
for k = 1:MaxIter
    tic;
    % 更新 X
    RHS = reshape((A'*y),dim) + mu*Z - DualZ;%D'*(Z2 - mu*Lmbd2);
    x = pcg_tnn(X0(:),A,RHS(:),dim,mu);
    X1 = reshape(x,dim);
    % 更新辅助变量 Z
    Z1 = permute(X1 + 1/mu*DualZ,shift_dim);
    Z = prox_tnn(Z1,lambda/mu,transform);
    Z = permute(Z,shift_dim);
    % 更新对偶变量
    DualZ = DualZ + mu * (X1-Z); 
    time(k) = toc;
    err = min(norm(X0(:)-X1(:),'fro')/max(norm(X0(:),'fro'),1),1); % RelErr
    [psnr1,ssim1] = msqia(X,X1);
%     maxP = max(abs(X(:)));
%     psnr2 = psnr(X,reshape(X1,dim),maxP)
%     ssim1 = ssim(X,reshape(X1,dim));
%     maxP = max(abs(X(:)));
%     psnr1 = PSNR(X,X1,maxP);
    fprintf('Iter = %g, cost time = %.2f, mu1=%.3f, RelErr = %.6f, PSNR = %.4f, SSIM = %.4f\n',k, time(k), mu,err,psnr1,ssim1);
    if err <= tol
        fprintf('<<<<<<<<<<<<<<<<<< ADMM convergenced >>>>>>>>>>>>>>>>\n');
        break;
    end
    X0 = X1;
    mu = min(mu * rho, 1e6); 
end
X_rec = X1;
end


%% This is soft thresholding operation
function X= MySoftTh(B,lambda)
X=sign(B).*max(0,abs(B)-lambda);
end