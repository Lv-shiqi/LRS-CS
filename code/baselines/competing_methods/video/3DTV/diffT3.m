function diffT_a = diffT3(Input, dim)

N    = prod(dim);
tenX = reshape(Input(1: N), dim);
tenY = reshape(Input((N+1):2*N), dim);
tenZ = reshape(Input((2*N+1):3*N),dim);
dfx     = diff(tenX, 1, 1);
dfy     = diff(tenY, 1, 2);
dfz     = diff(tenZ, 1, 3);
dfxT   = zeros(dim);
dfyT   = zeros(dim);
dfzT   = zeros(dim);
dfxT(1,:,:) = tenX(end, :, :) - tenX(1, :, :); %
dfxT(2:end,:,:) = -dfx;
dfyT(:,1,:)     =  tenY(:,end,:) - tenY(:,1,:);
dfyT(:,2:end,:) = -dfy;
dfzT(:,:,1) = tenZ(:,:,end) - tenZ(:,:,1);
dfzT(:,:,2:end) = -dfz;
diffT_a = dfxT + dfyT + dfzT ;
diffT_a = diffT_a(:);
end