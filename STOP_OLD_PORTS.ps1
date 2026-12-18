$ErrorActionPreference = 'Continue'
Write-Host ''
Write-Host 'NOVALAB - SHOW LOCAL SERVERS ON PORTS 8000 / 5173' -ForegroundColor Cyan
Write-Host 'This does NOT delete files, MT5 terminal, or open MT5 positions.'
Write-Host ''
$found = @()
foreach ($port in @(8000, 5173)) {
    $listeners = @(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue)
    foreach ($listener in $listeners) {
        $pidNumber = [int]$listener.OwningProcess
        $process = Get-CimInstance Win32_Process -Filter "ProcessId=$pidNumber" -ErrorAction SilentlyContinue
        $name = if ($null -ne $process) { $process.Name } else { '(unknown)' }
        $command = if ($null -ne $process) { $process.CommandLine } else { '(unknown)' }
        $found += [PSCustomObject]@{ Port = $port; PID = $pidNumber; Name = $name; Command = $command }
    }
}
$found = @($found | Sort-Object PID -Unique)
if ($found.Count -eq 0) { Write-Host 'No active server on those ports.' -ForegroundColor Green; exit 0 }
$found | Format-Table -Wrap -AutoSize
Write-Host 'WARNING: Other development apps could also use these ports.' -ForegroundColor Yellow
$answer = Read-Host 'Type STOP to terminate the listed PIDs, or press Enter to cancel'
if ($answer -cne 'STOP') { Write-Host 'Cancelled. No process changed.'; exit 0 }
foreach ($item in $found) {
    try {
        Stop-Process -Id $item.PID -Force -ErrorAction Stop
        Write-Host "Stopped PID $($item.PID)" -ForegroundColor Green
    } catch {
        Write-Host "Unable to stop PID $($item.PID): $($_.Exception.Message)" -ForegroundColor Red
    }
}
Write-Host 'Completed. Any existing MT5 orders remain on the broker.'
