# Third-party components

All original attribution headers and included license/readme files were preserved.
This inventory records evidence in the supplied files; it does not certify ownership
or redistribution permissions for components without an explicit supplied license.

| Component | Location | Supplied attribution / license evidence |
|---|---|---|
| TCTV comparison and organized baseline framework | code/baselines | Original README identifies Liu et al., Tensor Compressive Sensing Fused Low-Rankness and Local-Smoothness, AAAI 2023; no collection-wide license supplied |
| Transform tensor toolbox | code/baselines/lib/tensor | Source headers and original LRS README cite Canyi Lu, Xi Peng, Yunchao Wei, CVPR 2019; preserve headers |
| Walsh-Hadamard MEX | code/baselines/lib/sampling/fdWHtrans.cpp | Source credits Chengbo Li, Rice University, 2010; no separate license supplied |
| MC-BCS-SPL and motion compensation | code/baselines/competing_methods/video/MC_BCS_SPL | James E. Fowler; original README and LICENSE-GPL included; MEX C source included |
| TV-DCT / 3DTV | code/baselines/competing_methods/video | Preserve original headers; no separate license supplied in these directories |
| SparCS / TVAL3 / JTTV | code/baselines/competing_methods/HSI | Supplied readme.txt / ReadMeFirst.txt and source attribution retained |
| TNN / RTCS | code/baselines/competing_methods/shared | Source and organized baseline README retained; RTCS is the supplied local MATLAB implementation |
| Quality metrics | code/baselines/lib/metrics | Source attribution retained, including Yi Peng's ERGAS-related function |
| Preprocessed source data and archived reconstructions | data/ | Source provenance is in docs/PROVENANCE.md; no new data license assigned |

Where permission is unresolved, obtain permission or replace the affected public
distribution with an authorized original download/install mechanism. Source files
remain available locally for the authors' review; publishing this assembly does not
resolve missing upstream licenses.
