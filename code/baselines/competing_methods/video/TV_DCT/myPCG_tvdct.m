function x= myPCG_tvdct(x,A,T,mu,dim)
  temp =T(:);
  n = length(x);
  [x, ~] = pcg(@(x) Fun(x), temp, 1e-4,1000,[],[],x);   
    function y = Fun(x)
        phix = phiop(phiop(x,dim,1),dim,2);
        y = A'*(A*x) + mu*phix;
    end
end