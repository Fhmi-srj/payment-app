$ErrorActionPreference = 'SilentlyContinue'

$serverDir = Split-Path -Parent $PSScriptRoot
$cfDir = if (Test-Path "$env:USERPROFILE\.cloudflared-annajah\config.yml") {
    "$env:USERPROFILE\.cloudflared-annajah"
} elseif (Test-Path 'C:\cloudflared\config.yml') {
    'C:\cloudared'
} elseif (Test-Path (Join-Path $serverDir 'config.yml')) {
    $serverDir
} else {
    $null
}

$task = Get-ScheduledTask -TaskName 'AnnajahCloudflareTunnel'
if ($task) {
    Write-Host '[1/4] Menghentikan Scheduled Task AnnajahCloudflareTunnel...' -ForegroundColor Cyan
    Stop-ScheduledTask -TaskName 'AnnajahCloudflareTunnel'
}

if ($cfDir) {
    $procs = Get-CimInstance Win32_Process -Filter "Name='cloudflared.exe'" | Where-Object { $_.CommandLine -like "*$cfDir*" }
    foreach ($p in $procs) {
        Write-Host "[1/4] Menghentikan cloudflared annajah-app (PID $($p.ProcessId))..." -ForegroundColor Cyan
        Stop-Process -Id $p.ProcessId -Force
    }
}
Write-Host '[OK] Tunnel annajah-app dihentikan (autostart tetap aktif).' -ForegroundColor Green

$printTask = Get-ScheduledTask -TaskName 'AnnajahPrintServer'
if ($printTask) {
    Write-Host '[2/4] Menghentikan Scheduled Task AnnajahPrintServer...' -ForegroundColor Cyan
    Stop-ScheduledTask -TaskName 'AnnajahPrintServer'
}
$printProcs = Get-CimInstance Win32_Process -Filter "Name='php.exe'" | Where-Object { $_.CommandLine -like '*print-server.php*' }
foreach ($p in $printProcs) {
    Write-Host "[2/4] Menghentikan print-server (PID $($p.ProcessId))..." -ForegroundColor Cyan
    Stop-Process -Id $p.ProcessId -Force
}
Write-Host '[OK] Print Server dihentikan (autostart tetap aktif).' -ForegroundColor Green

$httpd = Get-Process httpd
if ($httpd) {
    Write-Host '[3/4] Menghentikan Apache (httpd.exe)...' -ForegroundColor Cyan
    Stop-Process -Name 'httpd' -Force
}
Write-Host '[OK] Apache dihentikan.' -ForegroundColor Green

$mysqld = Get-Process mysqld
if ($mysqld) {
    Write-Host '[4/4] Menghentikan MySQL (mysqld.exe)...' -ForegroundColor Cyan
    Stop-Process -Name 'mysqld' -Force
}
Write-Host '[OK] MySQL dihentikan.' -ForegroundColor Green
