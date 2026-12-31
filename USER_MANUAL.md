# PlantBGC-HGT V1 — Step-by-Step User Manual

Welcome to the complete, beginner-friendly guide for installing, running, customizing, and publishing with **PlantBGC-HGT V1**.

## 1. System Requirements & Hardware Matrix

| Environment | Recommended RAM | GPU / Accelerator | Typical Full V1 Runtime (`03→06`) | Default ESM-2 Model |
| :--- | :---: | :--- | :---: | :--- |
| **CPU (Laptop / Desktop)** | 16 GB | CPU only | ~8–15 min | `esm2_t12_35M_UR50D` |
| **NVIDIA Workstation (CUDA)** | 16–32 GB | RTX 3060 / 4090 (≥12 GB VRAM) | ~1–2 min | `esm2_t33_650M_UR50D` |
| **Apple Silicon (M1–M4)** | 16 GB | CPU / MPS fallback | ~6–10 min | `esm2_t12_35M_UR50D` |
| **Google Colab (T4 / L4 / A100)** | 12–40 GB | Tesla T4 (14.6 GB VRAM, `bf16`) | **~65 s** (`18.4 s` train + `43.6 s` IG) | `esm2_t33_650M_UR50D` |

## 2. Step-by-Step Installation

> **Important:** Do **NOT** install legacy `pyg_lib`, `torch_scatter`, `torch_sparse`, or `torch_cluster` wheels. PlantBGC-HGT V1 uses **pure `torch-geometric>=2.8.1`** to avoid C++ compilation crashes on Python 3.13 and PyTorch 2.14.x.

### Windows 10/11 (PowerShell)
```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
.\setup_windows.ps1
```
Manual alternative:
```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
```

### macOS (Apple Silicon & Intel) and Linux
```bash
chmod +x setup_mac_linux.sh
./setup_mac_linux.sh
source .venv/bin/activate
```
Conda/Mamba alternative:
```bash
conda env create -f environment.yml
conda activate plantbgc-hgt
```

### Google Colab
Upload this repository or mount Google Drive, then open `notebooks/06_Colab_v1_Full_Remediation_Pipeline.ipynb` and choose **Runtime → Change runtime type → T4 GPU**.

## 3. Running the Full V1 Pipeline (`01` → `06`)

All scripts resolve your workspace root automatically in this precedence order:
1. `--project-root /custom/path`
2. Environment variable `PLANTBGC_PROJECT_ROOT`
3. Google Colab Drive mount (if `/content/drive/MyDrive` exists)
4. Local default: `~/Documents/PlantBGC_HGT`

| Step | Command | Expected Output |
| :---: | :--- | :--- |
| **01** | `python scripts/01_download_data.py` | Downloads & checksums MIBiG 5.0, LOTUS v11, COCONUT 2.0 + `download_manifest.json` |
| **02** | `python scripts/02_audit_mibig5_plant_bgcs.py` | `03_Processed_Data/mibig_plant_bgc_audit.csv` (35 active true-plant BGCs) |
| **03** | `python scripts/03_v1_build_hetero_graph_enhanced.py --esm-model auto --stage-tmp` | `plant_bgc_hetero_graph_v1.pt`, `clean_active_plant_bgcs_v1.csv`, `splits_V1.parquet`, `step2d_graph_v1_stats.json` |
| **04** | `python scripts/04_v1_train_calibrated_conformal_hgt_nature.py --eval-modes lofo,logo,sgkf --seeds 42,123,777,2024,2026 --alpha 0.10 --resume` | `v1_metrics_summary.json`, `v1_calibration_and_conformal.csv`, `v1_fold_predictions.csv`, `v1_baseline_vs_v1_comparison.csv` |
| **05** | `python scripts/05_v1_smoothgrad_interpret_and_discovery_nature.py --smoothgrad-samples 32 --num-baselines 8` | `v1_smoothgrad_ig_attribution.csv`, `v1_interpretability_summary.json` |
| **06** | `python scripts/06_v1_generate_nature_figures.py` | 6 Nature (NPG)-style figures (300 DPI PNG + vector PDF + SVG) in `06_Figures_and_Tables/Nature_Figures_v1/` |

## 4. Using PlantBGC-HGT on Your Own Projects

- **Custom Workspace Directory:** Pass `--project-root /data/my_plant_study` or export `PLANTBGC_PROJECT_ROOT=/data/my_plant_study`.
- **Plugging In Your Own Candidate BGC Loci (`--extra-candidates-csv`):** Copy `examples/custom_candidates_template.csv`, populate your `plantiSMASH 2.0.4` or `GECCO 0.11.0` candidate windows, and run:
  ```bash
  python scripts/03_v1_build_hetero_graph_enhanced.py --extra-candidates-csv examples/custom_candidates_template.csv
  python scripts/04_v1_train_calibrated_conformal_hgt_nature.py --pretrain-silver --resume
  ```
  All external candidates are tagged `is_gold_mibig=0` and **strictly excluded** from gold MIBiG 5.0 evaluation folds!
- **Tuning Hyperparameters:** Customize `--seeds`, `--alpha` (conformal miscoverage, default `0.10` for 90% coverage), `--smoothgrad-samples`, and `--grad-clip-norm`.
- **Customizing the Nature (NPG) Palette:** Edit `NPG` and `MODEL_COLORS` at the top of `scripts/06_v1_generate_nature_figures.py`.

## 5. Interpreting Outputs

- **`v1_calibration_and_conformal.csv`**: Compare `raw`, `in_sample_T`, `inner_oof_T`, and `platt` across `LOFO`, `LOGO`, and `SGKF`. Verify `t_oof_hit_bound_folds` is `0/N`.
- **Conformal Prediction Sets**: Under high phylogenetic shift (`LOFO`), average set size near `1.7–1.9` flags genuine uncertainty (model abstains from overconfident singletons). Under denser `SGKF` splits, set size tightens (`1.399` at `0.944` coverage).
- **`v1_smoothgrad_ig_attribution.csv`**: Check `max / median` ratio (`2.53` in canonical V1, `0.0%` clip rate) to confirm stable attributions.
- **`Nature_Figures_v1/`**: Vector `.pdf`/`.svg` for journal production and 300 DPI `.png` for slides/preprints.

## 6. Troubleshooting FAQ

- **Windows PowerShell blocks `setup_windows.ps1`:** Run `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` first, or use `cmd` and invoke `.venv\Scripts\activate.bat`.
- **Windows long-path errors:** Enable long paths (`git config --system core.longpaths true`) or set `$env:PLANTBGC_PROJECT_ROOT = "C:\PlantBGC_HGT"`.
- **macOS SSL certificate errors:** Run `/Applications/Python 3.x/Install Certificates.command`.
- **macOS OpenMP conflict (`libomp`):** Export `KMP_DUPLICATE_LIB_OK=TRUE` before running LightGBM/PyTorch.
- **Colab Drive disconnect / timeout:** Re-run step `04` with `--resume` — every completed fold is saved in `04_Code_and_Models/checkpoints_V1/` and skipped automatically.
- **Missing SMILES in custom data:** Leave RDKit descriptor cells blank/`NaN` and set `has_smiles=0`. Do **not** zero-fill manually — `04_V1` performs strictly in-fold median imputation automatically.
- **CUDA mismatch:** Install matching PyTorch from `https://pytorch.org/get-started/locally/`, then run `pip install "torch-geometric>=2.8.1"`.