function obs=load_release_observation(dataset,rate)
root=setup_lrs_cs; dataset=string(dataset);
assert(isscalar(dataset)&&ismember(dataset,["Container","News","DCMall","Urbanpart"]));
assert(isscalar(rate)&&ismember(rate,[.01 .05 .1 .2 .3]));
old=rng;cleanup=onCleanup(@() rng(old));
prototype=PermuteWHT_partitioned(4,1,.5); %#ok<NASGU>
if ismember(dataset,["Container","News"])
 folder=fullfile(root,'data','video_shared_observations',dataset+"_64f");
 name=sprintf('%s64_sr%02d.mat',lower(dataset),round(100*rate));
else
 folder=fullfile(root,'data','hsi_shared_observations',dataset);
 name=sprintf('%s_sr%g.mat',lower(dataset),100*rate);
end
assert(isfile(fullfile(folder,name)),'Extract LRS-CS_data.zip to the same parent directory as the code archive.');
obs=load(fullfile(folder,name));
if ~isfield(obs,'reference'),obs.reference=obs.Xref;end
assert(isequal(size(obs.reference),obs.dim)&&obs.rate==rate&&obs.noiseStd==0);
assert(isequal(obs.A*obs.reference(:),obs.y),'Saved measurements do not match their reference.');
end
