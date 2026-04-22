# =============================================================================
# compile-deps.ps1 — Recompile requirements.txt and requirements-dev.txt
#
# Run this whenever you edit requirements.in or requirements-dev.in.
#
# Usage (from project root):
#   .\scripts\compile-deps.ps1
#
# It ensures dev always stays consistent with prod by using --constraint.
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

$pipCompile = Get-Command pip-compile -ErrorAction SilentlyContinue
if (-not $pipCompile) {
    Write-Error "pip-compile not found. Run: pip install pip-tools"
    exit 1
}

Write-Host ""
Write-Host "==> Compiling requirements.txt (production)..." -ForegroundColor Cyan
pip-compile --output-file=requirements.txt requirements.in
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host ""
Write-Host "==> Compiling requirements-dev.txt (with prod constraint)..." -ForegroundColor Cyan
pip-compile --output-file=requirements-dev.txt --constraint=requirements.txt requirements-dev.in
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host ""
Write-Host "==> Done. Review changes with: git diff requirements.txt requirements-dev.txt" -ForegroundColor Green
Write-Host "==> Install with:              pip-sync requirements.txt requirements-dev.txt" -ForegroundColor Green
Write-Host ""
