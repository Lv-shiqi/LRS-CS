# Source provenance

The LRS-CS solver and PCG are taken from the supplied LRS_TCTV_CS project. Tensor
transform helpers and directional differences match that project's dependencies.
Comparison algorithms, the sampling operator and quality metrics come from the
supplied organized tensor compressive-sensing experiment collection. Their original
headers, component README files and available licenses are retained.

The archived README files in this directory document the supplied source collections;
their historical paths/examples do not define the current release layout. Final
plotting inputs come from the supplied Container/News and DCMall/Urbanpart paper-data
collections. The full internal file-by-file source-path mapping is retained locally
by the authors rather than published as machine-specific paths.

The supplied source documentation attributes the preprocessed data to the TCTV
experiment materials (Liu et al., AAAI 2023). Container and News use 64 frames for
evaluation; source frame 65 is needed for MC-BCS-SPL's last reference. DCMall and
Urbanpart are band-normalized before measurement generation. The data archive
includes the actual fixed measurements, so readers need not regenerate random picks.

Release launchers, path handling and validation/plotting wrappers were added for this
distribution. The numerical LRS solver, PCG and quality functions were not rewritten.
The main README states validation limits. No separate final tuning tables are included.
No new third-party license or redistribution permission is asserted by this document.
