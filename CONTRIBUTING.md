# Contributing to PlantBGC-HGT

Contributions are welcome! Please follow these guidelines:

1. Fork the repository and create a feature branch.
2. Keep scripts in `scripts/` **100% standalone** (zero sibling-script imports) and cross-platform using `get_default_project_root()`.
3. Ensure `python -m py_compile scripts/*.py` passes and notebooks parse cleanly (checked automatically by GitHub Actions CI).
4. Do **not** commit large raw public archives (`*.tar.gz`, `*.csv.gz`, `*.zip`) or cached ESM-2 embeddings.
5. Open a pull request describing the motivation, anti-leakage verification, and test command run.
