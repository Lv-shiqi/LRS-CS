function report=validate_release
% Validate saved observations, adjoints and four two-iteration solver runs.
oldpath=path;oldrng=rng;cleanup=onCleanup(@() restore(oldpath,oldrng));
root=setup_lrs_cs;rng(17,'twister');
A=PermuteWHT_partitioned(20,3,.3);
x=randn(60,1);z=randn(size(A*x));
e=abs(dot(A*x,z)-dot(x,A'*z))/max(1,abs(dot(A*x,z)));
assert(e<1e-12,'Measurement adjoint check failed.');
u=randn(5,4,3);v=randn(size(u));
df={@diff_1,@diff_2,@diff_3};dt={@diff_1T,@diff_2T,@diff_3T};
for i=1:3
 du=df{i}(u);dv=dt{i}(v);
 assert(abs(dot(du(:),v(:))-dot(u(:),dv(:)))<1e-10,'Difference adjoint failed.');
end
for ds=["Container","News","DCMall","Urbanpart"]
 for rate=[.01 .05 .1 .2 .3]
  obs=load_release_observation(ds,rate); %#ok<NASGU>
  clear obs
 end
end
report=table();
for ds=["Container","News","DCMall","Urbanpart"]
 row=run_lrs_example(ds,.1,2);report=[report;row]; %#ok<AGROW>
end
out=fullfile(root,'validation');if ~isfolder(out),mkdir(out);end
writetable(report,fullfile(out,'smoke_results.csv'));
fprintf('RELEASE_SMOKE_PASS: 20 observations; adjoints; 4 datasets x 2 iterations.\n');
end
function restore(p,r)
path(p);rng(r);
end
