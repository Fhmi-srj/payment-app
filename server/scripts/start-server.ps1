$ErrorActionPreference = 'SilentlyContinue'

$serverDir = Split-Path -Parent $PSScriptRoot
$vbsPath   = Join-Path $serverDir 'annajah-tunnel.vbs'

$apacheRunning = Get-Process httpd
$mysqlRunning  = Get-Process mysqld

if (-not $apacheRunning -or -not $mysqlRunning) {
    if (Test-Path 'C:\laragon\laragon.exe') {
        Write-Host '[1/3] Menjalankan Laragon (Apache & MySQL)...' -ForegroundColor Cyan
        Start-Process 'C:\laragon\laragon.exe'
        Start-Sleep -Seconds 5
    }
} else {
    Write-Host '[1/3] Apache dan MySQL sudah berjalan.' -ForegroundColor Green
}

if (-not (Get-Process httpd)) {
    $httpdExe = Get-ChildItem 'C:\laragon\bin\apache\httpd-*\bin\httpd.exe' | Select-Object -First 1 -ExpandProperty FullName
    if ($httpdExe) {
        Start-Process $httpdExe -WindowStyle Hidden
        Start-Sleep -Seconds 2
    }
}

$cfDir = if (Test-Path "$env:USERPROFILE\.cloudflared-annajah\config.yml") {
    "$env:USERPROFILE\.cloudflared-annajah"
} elseif (Test-Path 'C:\cloudflared\config.yml') {
    'C:\cloudared'
} elseif (Test-Path (Join-Path $serverDir 'config.yml')) {
    $serverDir
} else {
    $null
}

if (-not $cfDir) {
    Write-Host '[X] Folder config tunnel (.cloudflared-annajah / C:\cloudflared) tidak ditemukan!' -ForegroundColor Red
    exit 1
}

$runningCf = Get-CimInstance Win32_Process -Filter "Name='cloudflared.exe'" | Where-Object { $_.CommandLine -like "*$cfDir*" }
if ($runningCf) {
    Write-Host '[2/3] Cloudflare Tunnel annajah-app sudah berjalan.' -ForegroundColor Green
} else {
    $task = Get-ScheduledTask -TaskName 'AnnajahCloudflareTunnel'
    if ($task) {
        Write-Host '[2/3] Menjalankan Cloudflare Tunnel via Scheduled Task...' -ForegroundColor Cyan
        Start-ScheduledTask -TaskName 'AnnajahCloudflareTunnel'
    } elseif (Test-Path $vbsPath) {
        Write-Host '[2/3] Menjalankan Cloudflare Tunnel via annajah-tunnel.vbs...' -ForegroundColor Cyan
        Start-Process 'C:\Windows\System32\wscript.exe' -ArgumentList "`"$vbsPath`""
    }
    Start-Sleep -Seconds 4
}

Write-Host '[3/3] Mengecek koneksi publik https://annajah-app.my.id/up ...' -ForegroundColor Cyan
try {
    $res = Invoke-WebRequest -Uri 'https://annajah-app.my.id/up' -UseBasicParsing -TimeoutSec 15
    Write-Host "[OK] Website AKTIF (HTTP $($res.StatusCode)) -> https://annajah-app.my.id" -ForegroundColor Green
} catch {
    Write-Host "[!] Belum merespons: $($_.Exception.Message)" -ForegroundColor Yellow
}
