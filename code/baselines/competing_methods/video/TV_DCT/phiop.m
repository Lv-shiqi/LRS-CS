function out = phiop(x,dim,option)
% impletion of tv-dct transform
% if length(size(x))~=3
%     disp('错误！输入需为三阶张量!')
% else
%     [n1,n2,n3] = size(x);
% end
n = prod(dim);
dctmat = dctmtx(dim(3));
field = [1,2];
x = x(:);
if ismember(option,field)
    switch option
        case 1
            x = reshape(x,dim);
            dctx = tmprod(x,dctmat,3);
            out1 = diff_1(dctx);
            out2 = diff_2(dctx);
            out = [out1(:);out2(:)];
        case 2
            x1 = reshape(x(1:n),dim);
            x2 = reshape(x(n+1:2*n),dim);
            out = diff_1T(x1) + diff_2T(x2);
            out = tmprod(out,dctmat',3);
            out = out(:);
    end
else
    disp('错误，option需要为1或2!')
end
