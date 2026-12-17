function result=run_baseline_examples(dataset,rate,maxIter)
% Baseline example settings are NOT guaranteed to reproduce final tuned scores.
if nargin<1,dataset="News";end
if nargin<2,rate=.1;end
if nargin<3,maxIter=200;end
old=path;cleanup=onCleanup(@() path(old));root=setup_lrs_cs;
addpath(fullfile(root,'code','baselines'));
out=fullfile(root,'outputs','baseline_examples');if ~isfolder(out),mkdir(out);end
switch string(dataset)
 case "News",result=demo_news_64f_shared(rate,maxIter,out);
 case "Container",result=demo_tctv_cs_video_shared(rate,maxIter,out);
 case "DCMall",result=demo_dcmall_cs_shared(rate,maxIter,out);
 case "Urbanpart",result=demo_urbanpart_cs_shared(rate,maxIter,out);
 otherwise,error('Unknown dataset.');
end
end
