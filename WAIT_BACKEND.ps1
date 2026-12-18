param([Parameter(Mandatory = $true)][string]$FailureFile)

$expectedVersion = (Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'frontend\package.json') | ConvertFrom-Json).version
if (-not $expectedVersion) {
    Write-Host '[ERROR] Cannot determine the NOVALAB version.' -ForegroundColor Red
    exit 1
}

$deadline = (Get-Date).AddMinutes(4)
while ((Get-Date) -lt $deadline) {
    try {
        $health = Invoke-RestMethod -Uri 'http://127.0.0.1:8000/api/health' -TimeoutSec 2
    } catch {
        $health = $null
    }

    if ($health) {
        if ($health.service -ne 'NOVALAB MT5 Local Dashboard' -or $health.version -ne $expectedVersion) {
            Write-Host "[ERROR] Port 8000 is responding, but it is not running NOVALAB $expectedVersion. Close the old backend window and retry." -ForegroundColor Red
            exit 1
        }
        if ($health.started -eq $true) {
            Write-Host "[OK] NOVALAB $expectedVersion backend is ready." -ForegroundColor Green
            exit 0
        }
    }

    if (Test-Path -LiteralPath $FailureFile) {
        Write-Host '[ERROR] Backend startup failed. See the first error in the NOVALAB Backend window.' -ForegroundColor Red
        exit 1
    }

    Start-Sleep -Seconds 1
}

Write-Host '[ERROR] The backend did not become ready within four minutes. Check the NOVALAB Backend window for setup progress or an error.' -ForegroundColor Red
exit 1
