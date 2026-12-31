#!/usr/bin/env bash
# One-click macOS / Linux installer for PlantBGC-HGT v1
set -euo pipefail
echo 'Creating virtual environment .venv...'
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
pip install -r requirements.txt
export PLANTBGC_PROJECT_ROOT="${PLANTBGC_PROJECT_ROOT:-$HOME/Documents/PlantBGC_HGT}"
echo "[OK] Ready! PLANTBGC_PROJECT_ROOT=$PLANTBGC_PROJECT_ROOT"
