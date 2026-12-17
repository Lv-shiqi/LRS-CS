function [x, flag, relres, iter] = lrs_tctv_pcg(x, A, T, mu, dim, pcg_tol, pcg_maxit)
    %% PCG initialization
    temp = T(:);
    %% Solve the linear system
    [x, flag, relres, iter] = pcg( ...
        @(z) Fun(z), temp, pcg_tol, pcg_maxit, [], [], x);
    %% Linear operator
    function y = Fun(z)
        x1 = reshape(z, dim);
        df = diff_1T(diff_1(x1)) ...
           + diff_2T(diff_2(x1)) ...
           + diff_3T(diff_3(x1));
        y = A'*(A*z) + mu*df(:);
    end
end
