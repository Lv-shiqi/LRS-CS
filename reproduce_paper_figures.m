function reproduce_paper_figures
% Regenerate final paper plots from archived results; this does not rerun solvers.
old=path;cleanup=onCleanup(@() path(old));root=setup_lrs_cs;
addpath(fullfile(root,'plots','video','code'));run_all_video_plots;
addpath(fullfile(root,'plots','hsi','code'));run_all_hsi_plots;
end
