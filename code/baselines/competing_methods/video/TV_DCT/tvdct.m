function [xrec, time] = tvdct(A, y, lambda, X, opts)
%% Problem formulation
%  min  1/2 || A (X) - y||^2 + lambda||TV(DCT(X))||_1
%  A: a cell of length m used to present the measurement
%  y: observed signal
%  lambda1: penalty parameters for tensor nuclear norm
%  X: true image
%% 主程序
% 初始化参数
dim = size(X);
X0 = zeros(dim);
Z = zeros(2*prod(dim),1);
DualZ = Z;
mu = opts.mu;
rho = opts.rho;
MaxIter = opts.MaxIter;
tol = opts.tol;
time = zeros(MaxIter,1);
% 主循环
for k = 1:MaxIter
    tic;
    % 更新 X
    tranxt = phiop(Z+DualZ/mu,dim,2);
    rhs = (A'*y) + mu * tranxt ;
    x = myPCG_tvdct(X0(:),A,rhs(:),mu,dim);
    X1 = reshape(x,dim);
    % 更新辅助变量
    tranx = phiop(x,dim,1) - DualZ/mu;
    Z = MySoftTh(tranx,lambda/mu);
    % 更新对偶变量
    DualZ = DualZ + mu*(Z - phiop(x,dim,1));
    time(k) = toc;
    relerr = min(norm(X0(:)-X1(:),'fro')/max(norm(X0(:),'fro'),1),1); % RelErr
    [psnr1,ssim1] = msqia(X,X1);
    fprintf('Iter = %g, cost time = %.2f, mu1=%.3f, RelErr = %.6f, PSNR = %.4f, SSIM = %.4f\n',k, time(k), mu,relerr,psnr1,ssim1);
    if relerr <= tol
        fprintf('<<<<<<<<<<<<<<<<<< ADMM convergenced >>>>>>>>>>>>>>>>\n');
        break;
    end
    X0 = X1;
    mu = min(mu * rho, 1e6); 
end
xrec = X1;
end


%% This is soft thresholding operation
function X= MySoftTh(B,lambda)
X=sign(B).*max(0,abs(B)-lambda);
end