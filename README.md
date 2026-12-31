# PlantBGC-HGT V1

[![Python 3.11–3.13](https://img.shields.io/badge/Python-3.11--3.13-3C5488?style=flat-square)](https://www.python.org/)
[![PyTorch Geometric >=2.8.1](https://img.shields.io/badge/PyG-%3E%3D2.8.1%20(pure)-E64B35?style=flat-square)](https://pytorch-geometric.readthedocs.io/)
[![License: MIT](https://img.shields.io/badge/License-MIT-00A087?style=flat-square)](LICENSE)
[![CI](https://img.shields.io/badge/CI-py__compile%20%2B%20AST-4DBBD5?style=flat-square)](.github/workflows/ci_syntax_check.yml)

**Leakage-controlled heterogeneous graph transformers with conformal uncertainty and SmoothGrad attribution for plant biosynthetic gene cluster mining.**

![Graphical Abstract](assets/graphical_abstract.jpg)

## Overview

Plant biosynthetic gene clusters (BGCs) encode clinically vital terpenoids, alkaloids, and defense metabolites, yet remain orders of magnitude scarcer than bacterial operons. **PlantBGC-HGT V1** provides a turnkey, leak-free benchmark and cross-platform pipeline that:

1. **Audits MIBiG 5.0** (3,234 → 35 active true-plant BGCs + 28 matched flanking non-BGC windows).
2. **Builds a pathway-pruned heterogeneous graph** integrating LOTUS v11 (22 NPClassifier pathways), ESM-2 embeddings (`PCA-16`), RDKit descriptors + folded 128-bit Morgan fingerprints (`PCA-8`), 14 leak-free gene-level enzyme-domain indicators, and explicit missing-modality masks with strictly in-fold median imputation.
3. **Trains residual-gated `HGTConv_v1` & `CompactSAGEv1`** across `LOFO` (family), `LOGO` (genus), and `SGKF` (4-fold genus-grouped) splits with **5 matched seeds**.
4. **Calibrates & quantifies uncertainty** via log-space inner-OOF temperature scaling (`T ∈ [0.05, 50.0]`, **0/56 saturated folds**), Platt scaling, and Split Conformal Prediction (`1 - α = 0.90`).
5. **Explains predictions** with SmoothGrad-IG / Expected Gradients (**5,820× reduction** of single-path attribution spikes; max/median ratio **2.53**) and exports **6 Nature (NPG)-style publication figures**.

## Verified V1 Headline Results (`inner_oof_T`, Matched 5 Seeds)

| Scheme | Task | Model | *n* | AUPRC | AUROC | F1 | Brier | 5-bin ECE | Conformal Cov. / Set Size | T Hit Bound |
| :--- | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **LOFO** | `is_bgc_strict` | `HGTConv_v1` | 53 | 0.647 | 0.561 | 0.490 | 0.236 | **0.005** | 1.000 / 1.909 | **0/3** |
| **LOFO** | `is_terpene_full` | `HGTConv_v1` | 19 | **0.986** | **0.977** | **0.870** | **0.098** | **0.127** | 1.000 / 1.672 | **0/3** |
| **LOGO** | `is_bgc_strict` | `CompactSAGEv1` | 52 | **0.727** | **0.614** | 0.566 | 0.224 | **0.018** | 1.000 / 1.762 | **0/7** |
| **LOGO** | `is_terpene_full` | `HGTConv_v1` | 29 | 0.932 | 0.879 | **0.900** | 0.123 | 0.112 | 0.805 / 1.149 | **0/7** |
| **SGKF** | `is_bgc_strict` | `CompactSAGEv1` | 63 | 0.717 | 0.609 | 0.548 | 0.224 | **0.012** | 1.000 / 1.882 | **0/4** |
| **SGKF** | `is_terpene_full` | `HGTConv_v1` | 35 | **0.954** | **0.890** | 0.880 | 0.134 | **0.083** | **0.944** / 1.399 | **0/4** |

## 3-Step Quick Start

### Windows (PowerShell)
```powershell
.\setup_windows.ps1
python scripts/01_download_data.py
python scripts/03_v1_build_hetero_graph_enhanced.py --esm-model auto --stage-tmp
```

### macOS & Linux (Bash / Zsh)
```bash
chmod +x setup_mac_linux.sh && ./setup_mac_linux.sh
source .venv/bin/activate
python scripts/01_download_data.py && python scripts/02_audit_mibig5_plant_bgcs.py
python scripts/03_v1_build_hetero_graph_enhanced.py && python scripts/04_v1_train_calibrated_conformal_hgt_nature.py --eval-modes lofo,logo,sgkf --resume
python scripts/05_v1_smoothgrad_interpret_and_discovery_nature.py && python scripts/06_v1_generate_nature_figures.py
```

### Google Colab (GPU)
Open `notebooks/06_Colab_v1_Full_Remediation_Pipeline.ipynb` (runs `03 → 04 → 05` with AMP `bf16`/`fp16` and Drive checkpointing) followed by `notebooks/07_Colab_v1_Nature_Figures.ipynb`.

> **Dependency Note:** Uses **pure `torch-geometric>=2.8.1`** (no `pyg_lib`/`torch_scatter` C++ wheel builds required on Python 3.13 / PyTorch 2.14.x). See **[USER_MANUAL.md](USER_MANUAL.md)** for full instructions, custom datasets, troubleshooting, and Zenodo DOI minting.

## Repository Map

| Path | Description |
| :--- | :--- |
| `scripts/` | 6 standalone cross-platform V1 scripts (`01`–`06`) |
| `notebooks/` | Validated Google Colab GPU & Nature figure notebooks |
| `assets/` | Graphical abstract + 6 Nature (NPG)-style 300 DPI PNG figures |
| `results_reference/` | Verified V1 JSON/CSV benchmark, calibration & attribution outputs |
| `examples/` | `custom_candidates_template.csv` & `config_example.yaml` |
| `USER_MANUAL.md` | Exhaustive beginner-to-advanced user guide |
| `CITATION.cff` / `LICENSE` | CITATION metadata & MIT License |

## Citation & License

Released under the **MIT License** (`LICENSE`). Cite using `CITATION.cff` or:

> [AUTHOR_NAMES]. *Leakage-controlled heterogeneous graph transformers with conformal uncertainty and SmoothGrad attribution for plant biosynthetic gene cluster mining.* v3.0.0 (2026). Zenodo DOI: `[ZENODO_DOI]`.
