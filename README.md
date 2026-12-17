# LRS-CS: Tensor Compressive Sensing via Low-Rank--Sparse Gradient Decomposition

Authors: Shiqi Lv, Nan Zhang, Jingyao Hou. Prepared 2026-12-17.
Affiliations: China West Normal University; Henan University of Industry Technology.
Article DOI: not assigned/verified in this distribution. No code DOI has been assigned.
Repository: https://github.com/Lv-shiqi/LRS-CS

This artifact implements low-rank/sparse gradient decomposition with ADMM, tensor
singular-value thresholding, soft thresholding, and conjugate-gradient linear solves.
It contains executable examples for four datasets, comparison implementations,
fixed noiseless observations, and archived results for the manuscript's figures.
Executable examples use demonstration defaults. Separate final tuning tables are
not included, so solver examples do not claim to reproduce all final tuned manuscript
numbers. Archived paper results are provided separately for figure regeneration.

## Install

1. Download this repository with Code > Download ZIP, then extract it, or clone it.
2. Once the data release is available, download LRS-CS_data.zip from this repository's
   Releases page: https://github.com/Lv-shiqi/LRS-CS/releases . If there is no release
   or data attachment yet, the authors have not completed the data upload.
3. The data archive contains a top-level LRS-CS folder. Copy its data folder into
   this repository's root; keep the complete data directory, including its MATLAB
   observation loaders and generation scripts. Do not nest a second LRS-CS folder.
4. The completed layout has README.md, setup_lrs_cs.m, code/, plots/, validation/
   and data/ side by side. The repository ZIP alone contains no experimental data.

The published data archive is about 1.93 GB (about 1.79 GiB). Its expected SHA256 is
recorded in validation/DATA_ARCHIVE_SHA256.csv. The code/data archives are supplements;
GitHub itself does not verify code execution or assign a code DOI on repository creation.
Windows x64 MATLAB R2023b is the reference environment. MATLAB is separately licensed.
Allow at least 8 GB free disk space including archives, extraction, and outputs;
8 GB RAM is the manuscript environment, with more potentially needed for large HSI
experiments and comparisons. Extraction takes minutes depending on disk speed.
Run setup_lrs_cs once from the release root; do NOT use addpath(genpath(pwd)), which
may shadow helper functions. The source directories and manuscript were not modified.

Windows MEX binaries are supplied. On Linux/Code Ocean/macOS use a configured C++
compiler and `build_mex`; `build_mex(true)` additionally compiles MC-BCS-SPL's C code.
Linux and Code Ocean have not been validated here. The full comparison examples need
Image Processing Toolbox and Statistics and Machine Learning Toolbox; original
component readmes describe additional requirements. Current validation environment
and results appear in validation/environment.txt and validation/VALIDATION.md.

## Run

```matlab
cd('path/to/LRS-CS')
setup_lrs_cs
validate_release                        % all observations + short solver checks
run_lrs_example("News",0.10)             % 200-iteration cap, demo defaults
run_lrs_example("DCMall",0.10)
run_lrs_example("Urbanpart",0.10)
run_lrs_example("Container",0.10)
reproduce_paper_figures                  % redraw archived paper results
% run_baseline_examples("News",.1)       % comparison examples, not final tuned runs
```

run_lrs_example accepts dataset, nominal sampling ratio, and optionally iteration cap.
Supported ratios are 1%, 5%, 10%, 20%, and 30%. Results are saved into a fresh
outputs/lrs subfolder. Reconstruction suites take minutes to hours; short solver
checks are not full scientific reproductions. Saved outputs retain measured values
without clipping, enhancement, refitting, or substitution of archived scores.

## Data and paper correspondence

Container/News use 144x176x64 tensors; DCMall is 200x200x160 and Urbanpart 256x256x185.
All 20 original fixed observations and four preprocessed source datasets are included.
Most methods use the same fixed Walsh-Hadamard observations. MC-BCS-SPL has its own
block sampler, a 70% key-frame rate, and needs source frame 65 as a final reference;
it must not be described as using the identical observation vector as all methods.

data/paper_video includes the five-ratio comparison scores, SR10 per-frame scores,
frame-40 images, and SR10 full reconstructions for all eight methods on both videos.
data/paper_hsi includes comparison score tables, SR10 band curves, band-93 images,
and all eight SR10 full reconstructed tensors on both HSI datasets. LRS-TCTV-CS in
historical tables is labeled LRS-CS in the manuscript. Separate parameter columns
and source paths carrying tuning information were removed from shared score CSVs;
numeric quality scores and reconstruction pixels were preserved.

reproduce_paper_figures verifies archived inputs and writes outputs/video and
outputs/hsi. It redraws video sampling-ratio/frame curves and image panels, HSI
band curves and image panels. HSI sampling-ratio tables remain CSV inputs to the
manuscript; no automatic LaTeX table export is claimed. Redrawing archived results
is distinct from recomputing those results with the solvers.

## Limitations and metric convention

No complete exact rerun of all paper tables is claimed: final tuning tables are
intentionally omitted and baseline example defaults differ from final tuned runs.
Historical quality metrics and runtimes may come from different runs; they do not
constitute a new controlled runtime comparison. Stored paper results can be redrawn.

Original quality functions are unchanged. ERGAS in the supplied implementation uses
data scaled by 255 and `100*sqrt(mean(MSE_band/mean_reference_band))`; the denominator
is a mean, not a squared mean. This differs from the common ERGAS convention. The
authors should review the manuscript's metric naming/definition; no formula or scores
were silently altered during packaging. PSNR and SSIM are frame/band means.

Third-party attribution/readmes/licenses are retained; no blanket MIT/CC license was
assigned. See LICENSE_NOTICE.md and THIRD_PARTY_NOTICES.md to confirm permissions
before public distribution. docs/PROVENANCE.md describes the supplied sources and changes. Source file headers
and component licenses are retained. validation/SHA256SUMS.csv records the files
distributed in this code repository; DATA_ARCHIVE_SHA256.csv identifies the data archive.

IEEE Access code supplements are optional for ordinary submissions. Optional artifact
review has additional completeness, documentation, persistent DOI and versioning needs:
https://ieeeaccess.ieee.org/authors/reproducibility/
https://ieeeaccess.ieee.org/authors/preparing-your-article/
