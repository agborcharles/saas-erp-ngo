# =============================================================================
# install-deps.ps1 — Synchronize venv with requirements.txt + requirements-dev.txt
#
# Run this whenever you want to install or update Python dependencies.
# It ALWAYS uses both files, so your dev tooling can never be silently removed.
#
# Usage (from project root):
#   .\scripts\install-deps.ps1
# =============================================================================

$ErrorActionPreference = "Stop"

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$backendDir = Join-Path (Split-Path -Parent $scriptRoot) "backend"

if (-not (Test-Path $backendDir)) {
    Write-Error "backend/ folder not found at: $backendDir"
    exit 1
}

Set-Location $backendDir

if (-not $env:VIRTUAL_ENV) {
    Write-Error "Virtual environment is not activated. Run: .\.venv\Scripts\Activate.ps1"
    exit 1
}

if (-not (Test-Path "requirements.txt")) {
    Write-Error "requirements.txt not found. Run: .\scripts\compile-deps.ps1 first."
    exit 1
}
if (-not (Test-Path "requirements-dev.txt")) {
    Write-Error "requirements-dev.txt not found. Run: .\scripts\compile-deps.ps1 first."
    exit 1
}

$pipSync = Get-Command pip-sync -ErrorAction SilentlyContinue
if (-not $pipSync) {
    Write-Error "pip-sync not found. Run: pip install pip-tools"
    exit 1
}

Write-Host ""
Write-Host "==> Syncing venv with requirements.txt AND requirements-dev.txt..." -ForegroundColor Cyan
Write-Host ""
pip-sync requirements.txt requirements-dev.txt
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host ""
Write-Host "==> Done. Verify with:" -ForegroundColor Green
Write-Host "      python -c `"import django, pytest, bandit; print('OK')`"" -ForegroundColor Green
Write-Host ""
