# One-click Windows PowerShell installer for PlantBGC-HGT v1
$ErrorActionPreference = 'Stop'
Write-Host 'Creating virtual environment .venv...' -ForegroundColor Cyan
python -m venv .venv
& .\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements.txt
if (-not $env:PLANTBGC_PROJECT_ROOT) {
    $env:PLANTBGC_PROJECT_ROOT = Join-Path $HOME 'Documents\PlantBGC_HGT'
}
Write-Host "[OK] Ready! PLANTBGC_PROJECT_ROOT=$env:PLANTBGC_PROJECT_ROOT" -ForegroundColor Green
