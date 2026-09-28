$ErrorActionPreference = 'Stop'

$serviceDirectory = Split-Path -Parent $MyInvocation.MyCommand.Path
$environmentDirectory = Join-Path $serviceDirectory '.venv'
$python = Join-Path $environmentDirectory 'Scripts\python.exe'
$lockedRequirements = Join-Path $serviceDirectory 'requirements-lock.txt'

if (-not (Test-Path -LiteralPath $python)) {
    py -3 -m venv $environmentDirectory
}

& $python -m pip install --requirement $lockedRequirements
& $python -m pip check

Write-Host 'AI environment is ready. Start it with: .\run.ps1'
