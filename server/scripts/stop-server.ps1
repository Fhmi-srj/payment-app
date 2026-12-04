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
    Write-Host '[1/3] Menghentikan Scheduled Task AnnajahCloudflareTunnel...' -ForegroundColor Cyan
    Stop-ScheduledTask -TaskName 'AnnajahCloudflareTunnel'
}

if ($cfDir) {
    $procs = Get-CimInstance Win32_Process -Filter "Name='cloudflared.exe'" | Where-Object { $_.CommandLine -like "*$cfDir*" }
    foreach ($p in $procs) {
        Write-Host "[1/3] Menghentikan cloudflared annajah-app (PID $($p.ProcessId))..." -ForegroundColor Cyan
        Stop-Process -Id $p.ProcessId -Force
    }
}
Write-Host '[OK] Tunnel annajah-app dihentikan (autostart tetap aktif).' -ForegroundColor Green

$httpd = Get-Process httpd
if ($httpd) {
    Write-Host '[2/3] Menghentikan Apache (httpd.exe)...' -ForegroundColor Cyan
    Stop-Process -Name 'httpd' -Force
}
Write-Host '[OK] Apache dihentikan.' -ForegroundColor Green

$mysqld = Get-Process mysqld
if ($mysqld) {
    Write-Host '[3/3] Menghentikan MySQL (mysqld.exe)...' -ForegroundColor Cyan
    Stop-Process -Name 'mysqld' -Force
}
Write-Host '[OK] MySQL dihentikan.' -ForegroundColor Green
