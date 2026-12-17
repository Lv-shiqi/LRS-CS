function x = pcg_tnn(x,A,T,~,mu)
    multiply = @(z) A'*(A*z) + mu*z;
    [x, ~] = pcg(multiply,T(:),1e-4,1000,[],[],x);
end
