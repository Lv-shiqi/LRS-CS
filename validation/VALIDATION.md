# Validation performed on 2026-12-17

PASS: Windows x64 MATLAB R2023b, single numerical computation thread; see
environment.txt for installed MATLAB/toolbox versions. The manuscript's reported
hardware was not assumed to be the validation machine.

- All 20 saved observation files load successfully and satisfy A*reference(:)==y.
- Measurement operator and all three difference/adjoint pairs pass inner-product checks.
- Container, News, DCMall and Urbanpart run for two ADMM iterations at SR10 and
  return finite, real reconstructions with the expected dimensions.
- A separate five-iteration News SR10 example completes with the supplied demo defaults.
- Both final video and HSI plotting workflows complete using archived data. Their
  embedded checks verify the consistency of final per-frame/per-band metrics,
  SR10 summaries, frame-40 / band-93 inputs, and full archived reconstructions.
- The LRS-CS solver/PCG and quality functions are byte-for-byte unchanged. Tensor
  transform and difference dependencies match those in the original LRS project.
- Separate final parameter tables, tuning records and tuning columns in exported
  score CSVs are excluded at the authors' request. Required source defaults remain.
- Original data-archive members were CRC/SHA256 checked during packaging. The current
  repository checksums are in SHA256SUMS.csv; the data archive's checksum is in
  DATA_ARCHIVE_SHA256.csv. This GitHub preparation changes documentation only;
  all executable MATLAB files remain identical to the validated source release.
- Machine-specific source mappings and raw run logs are omitted. The public
  environment summary excludes the local MATLAB license identifier.

These checks demonstrate executable example paths and archived-figure consistency.
They do NOT establish exact reproduction of every final tuned paper result. No full
200-iteration four-dataset suite or complete baseline suite was run for this release.
Linux, Code Ocean, MEX recompilation and all baseline executions remain unverified.
No persistent DOI, publication link, reproducibility badge, or new license is asserted.
