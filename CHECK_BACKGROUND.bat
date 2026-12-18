@echo off
setlocal
echo NOVALAB background diagnostics - read only
powershell -NoProfile -Command "try { $h=Invoke-RestMethod -TimeoutSec 5 -Uri 'http://127.0.0.1:8000/api/health'; $h | Select-Object version,started,worker_heartbeat_utc,protection_alive,protection_heartbeat_utc,equity_sample_error | Format-List; $h.diagnostics | Format-List; if (-not $h.started -or -not $h.protection_alive -or $h.diagnostics.alerts.Count -gt 0 -or $h.diagnostics.backup_error) { exit 1 } } catch { Write-Host $_.Exception.Message; exit 1 }"
set "RESULT=%ERRORLEVEL%"
pause
exit /b %RESULT%
