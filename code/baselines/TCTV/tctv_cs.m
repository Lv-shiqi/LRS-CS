function [X_rec, time, err] = tctv_cs(A, y, lambda, X, opts)
%% Problem formulation
%  min  1/2 || A x - y||^2 + lambda\sum_{i=1}^3  ||\nabla_i X||_{*L}
%  A: a cell of length m used to present the measurement
%  y: observed signal
%  lambda1: penalty parameters for tensor nuclear norm
%  X: true image
%% 主程序
% 初始化参数
dim = size(X);
X0 = zeros(dim);
Z1 = X0; Z2 = X0; Z3 = X0;
DualZ1 = Z1; DualZ2 = Z2; DualZ3 = Z3;
mu = opts.mu;
rho = opts.rho;
shift_dim = opts.shift_dim;
transform = opts.transform;
MaxIter = opts.MaxIter;
tol = opts.tol;
time = zeros(MaxIter,1); err = time;
% 主循环
for k = 1:MaxIter
    tic;
    % 更新 X
    df1 = diff_1T(Z1 + DualZ1/mu);
    df2 = diff_2T(Z2 + DualZ2/mu);
    df3 = diff_3T(Z3 + DualZ3/mu);
    df = df1 + df2 + df3;
    rhs = (A'*y) + mu * df(:);
    x = tctv_pcg(X0(:),A,rhs(:),mu,dim);
    X1 = reshape(x,dim);
%     X_show = permute(X1,shift_dim);
    % 更新辅助变量 Z
    Z11 = permute(diff_1(X1) - 1/mu*DualZ1,shift_dim);
    Z22 = permute(diff_2(X1) - 1/mu*DualZ2,shift_dim);
    Z33 = permute(diff_3(X1) - 1/mu*DualZ3,shift_dim);
    Z1 = prox_tnn(Z11,lambda/mu,transform);
    Z2 = prox_tnn(Z22,lambda/mu,transform);
    Z3 = prox_tnn(Z33,lambda/mu,transform);
    Z1 = permute(Z1,shift_dim);
    Z2 = permute(Z2,shift_dim);
    Z3 = permute(Z3,shift_dim);
    % 更新对偶变量
    DualZ1 = DualZ1 + mu * (Z1 - diff_1(X1)); 
    DualZ2 = DualZ2 + mu * (Z2 - diff_2(X1)); 
    DualZ3 = DualZ3 + mu * (Z3 - diff_3(X1)); 
    time(k) = toc;
    err(k)  = RelErr(X,X1);
    relerr = min(norm(X0(:)-X1(:),'fro')/max(norm(X0(:),'fro'),1),1); % RelErr
    [psnr1,ssim1] = msqia(X,X1);
%     maxP = max(abs(X(:)));
%     psnr1 = psnr(X,reshape(X1,dim),maxP);
%     ssim1 = ssim(X,reshape(X1,dim));
    fprintf('Iter = %g, cost time = %.2f, mu1=%.3f, RelErr = %.6f, PSNR = %.4f, SSIM = %.4f\n',k, time(k), mu,err(k),psnr1,ssim1);
%     if relerr <= tol
%         fprintf('<<<<<<<<<<<<<<<<<< ADMM convergenced >>>>>>>>>>>>>>>>\n');
%         break;
%     end
    X0 = X1;
    mu = min(mu * rho, 1e6); 
end
X_rec = X1;
end


%% This is soft thresholding operation
function X= MySoftTh(B,lambda)
X=sign(B).*max(0,abs(B)-lambda);
end