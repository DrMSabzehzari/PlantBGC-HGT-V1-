# Changelog

## [v3.0.0] - 2026-12-30
### Added
- Canonical V1 standalone cross-platform pipeline (`scripts/01`–`06`) and Colab notebooks.
- Log-space inner-OOF temperature scaling (`T in [0.05, 50.0]`): **0/56** boundary-saturated folds.
- Platt scaling comparison and distribution-free Split Conformal Prediction (`1 - alpha = 0.90`).
- Matched 5-seed ensembling (`42, 123, 777, 2024, 2026`) across both inner and outer CV loops.
- Multi-scheme phylogenetic evaluation: `LOFO` (family), `LOGO` (genus), and `SGKF` (4-fold genus-grouped).
- 14 strictly leak-free gene-level enzyme-family indicators parsed solely from MIBiG 5.0 `genes.annotations`.
- Folded 128-bit RDKit Morgan fingerprints with strictly in-fold `PCA(k=8)`.
- Missing-modality indicator masks + strictly in-fold median imputation for missing RDKit descriptors.
- SmoothGrad-IG / Expected Gradients (`N=32`, 8 baselines, norm-clipping diagnostics; max/median = `2.53`).
- Runnable Stage-1 silver-label pretraining hook (`--extra-candidates-csv`, `--pretrain-silver`).
- Nature (NPG)-style publication figure suite (`Fig1`–`Fig6`, 300 DPI PNG + vector PDF + SVG).
- One-click Windows/macOS/Linux installers and GitHub Actions CI syntax check.
