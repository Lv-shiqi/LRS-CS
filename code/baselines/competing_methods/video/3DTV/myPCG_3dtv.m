function x= myPCG_3dtv(x,A,T,mu,dim)
  temp =T(:);
  n = length(x);
  [x, ~] = pcg(@(x) Fun(x), temp, 1e-4,1000,[],[],x);   
    function y = Fun(x)
        phix = diffT3(diff3(x,dim),dim);
        y = A'*(A*x) + mu*phix;
    end
end