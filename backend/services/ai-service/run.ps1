$ErrorActionPreference = 'Stop'

class AIServiceRunner {
    [string]$ServiceDirectory
    [string]$Python
    [string]$Classifier
    [string]$Vectorizer
    [string]$HostAddress
    [int]$Port

    AIServiceRunner([string]$serviceDirectory) {
        $this.ServiceDirectory = $serviceDirectory
        $this.Python = Join-Path $serviceDirectory '.venv\Scripts\python.exe'
        $this.Classifier = Join-Path $serviceDirectory 'model\classifier.joblib'
        $this.Vectorizer = Join-Path $serviceDirectory 'model\vectorizer.joblib'
        $this.HostAddress = '127.0.0.1'
        $this.Port = 5004
    }

    [void] Validate() {
        if (-not (Test-Path -LiteralPath $this.Python)) {
            throw 'AI environment is missing. Run .\setup.ps1 once before starting the service.'
        }

        if (-not (Test-Path -LiteralPath $this.Classifier) -or
            -not (Test-Path -LiteralPath $this.Vectorizer)) {
            throw 'AI model files are missing. Run .\.venv\Scripts\python.exe train.py first.'
        }
    }

    [void] Run() {
        $this.Validate()
        Push-Location $this.ServiceDirectory
        try {
            & $this.Python -m uvicorn app:app --host $this.HostAddress --port $this.Port
        } finally {
            Pop-Location
        }
    }
}

$aiServiceRunner = [AIServiceRunner]::new($PSScriptRoot)
$aiServiceRunner.Run()
