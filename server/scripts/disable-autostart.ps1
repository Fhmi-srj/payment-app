$ErrorActionPreference = 'SilentlyContinue'

$serverDir = Split-Path -Parent $PSScriptRoot
$cfDir = if (Test-Path "$env:USERPROFILE\.cloudflared-annajah\config.yml") {
    "$env:USERPROFILE\.cloudflared-annajah"
} elseif (Test-Path 'C:\cloudflared\config.yml') {
    'C:\cloudflared'
} elseif (Test-Path (Join-Path $serverDir 'config.yml')) {
    $serverDir
} else {
    $null
}

$task = Get-ScheduledTask -TaskName 'AnnajahCloudflareTunnel'
if ($task) {
    Stop-ScheduledTask -TaskName 'AnnajahCloudflareTunnel'
    Unregister-ScheduledTask -TaskName 'AnnajahCloudflareTunnel' -Confirm:$false
    Write-Host '[OK] Autostart task AnnajahCloudflareTunnel dihapus.' -ForegroundColor Green
} else {
    Write-Host '[!] Task AnnajahCloudflareTunnel memang tidak terdaftar.' -ForegroundColor Yellow
}

if ($cfDir) {
    $procs = Get-CimInstance Win32_Process -Filter "Name='cloudflared.exe'" | Where-Object { $_.CommandLine -like "*$cfDir*" }
    foreach ($p in $procs) {
        Stop-Process -Id $p.ProcessId -Force
        Write-Host "[OK] Proses cloudflared annajah-app (PID $($p.ProcessId)) dihentikan." -ForegroundColor Green
    }
}

$printTask = Get-ScheduledTask -TaskName 'AnnajahPrintServer'
if ($printTask) {
    Stop-ScheduledTask -TaskName 'AnnajahPrintServer'
    Unregister-ScheduledTask -TaskName 'AnnajahPrintServer' -Confirm:$false
    Write-Host '[OK] Autostart task AnnajahPrintServer dihapus.' -ForegroundColor Green
} else {
    Write-Host '[!] Task AnnajahPrintServer memang tidak terdaftar.' -ForegroundColor Yellow
}

$printProcs = Get-CimInstance Win32_Process -Filter "Name='php.exe'" | Where-Object { $_.CommandLine -like '*print-server.php*' }
foreach ($p in $printProcs) {
    Stop-Process -Id $p.ProcessId -Force
    Write-Host "[OK] Proses print-server (PID $($p.ProcessId)) dihentikan." -ForegroundColor Green
}
