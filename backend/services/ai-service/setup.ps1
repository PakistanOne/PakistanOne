$ErrorActionPreference = 'Stop'

class AIEnvironmentSetup {
    [string]$ServiceDirectory
    [string]$EnvironmentDirectory
    [string]$Python
    [string]$LockedRequirements

    AIEnvironmentSetup([string]$serviceDirectory) {
        $this.ServiceDirectory = $serviceDirectory
        $this.EnvironmentDirectory = Join-Path $serviceDirectory '.venv'
        $this.Python = Join-Path $this.EnvironmentDirectory 'Scripts\python.exe'
        $this.LockedRequirements = Join-Path $serviceDirectory 'requirements-lock.txt'
    }

    [void] EnsureEnvironment() {
        if (-not (Test-Path -LiteralPath $this.Python)) {
            py -3 -m venv $this.EnvironmentDirectory
        }
    }

    [void] InstallDependencies() {
        & $this.Python -m pip install --requirement $this.LockedRequirements
        & $this.Python -m pip check
    }

    [void] Run() {
        $this.EnsureEnvironment()
        $this.InstallDependencies()
        Write-Host 'AI environment is ready. Start it with: .\run.ps1'
    }
}

$aiEnvironmentSetup = [AIEnvironmentSetup]::new($PSScriptRoot)
$aiEnvironmentSetup.Run()
