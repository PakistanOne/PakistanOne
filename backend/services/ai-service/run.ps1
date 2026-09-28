$ErrorActionPreference = 'Stop'

$serviceDirectory = Split-Path -Parent $MyInvocation.MyCommand.Path
$python = Join-Path $serviceDirectory '.venv\Scripts\python.exe'
$classifier = Join-Path $serviceDirectory 'model\classifier.joblib'
$vectorizer = Join-Path $serviceDirectory 'model\vectorizer.joblib'

if (-not (Test-Path -LiteralPath $python)) {
    throw 'AI environment is missing. Run .\setup.ps1 once before starting the service.'
}

if (-not (Test-Path -LiteralPath $classifier) -or
    -not (Test-Path -LiteralPath $vectorizer)) {
    throw 'AI model files are missing. Run .\.venv\Scripts\python.exe train.py first.'
}

Push-Location $serviceDirectory
try {
    & $python -m uvicorn app:app --host 127.0.0.1 --port 5004
} finally {
    Pop-Location
}
