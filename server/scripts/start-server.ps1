$ErrorActionPreference = 'SilentlyContinue'

$serverDir    = Split-Path -Parent $PSScriptRoot
$projectDir   = Split-Path -Parent $serverDir
$vbsPath      = Join-Path $serverDir 'annajah-tunnel.vbs'
$printVbsPath = Join-Path $serverDir 'print-server.vbs'
$printScript  = Join-Path $projectDir 'print-server\print-server.php'

$apacheRunning = Get-Process httpd
$mysqlRunning  = Get-Process mysqld

if (-not $apacheRunning -or -not $mysqlRunning) {
    if (Test-Path 'C:\laragon\laragon.exe') {
        Write-Host '[1/4] Menjalankan Laragon (Apache & MySQL)...' -ForegroundColor Cyan
        Start-Process 'C:\laragon\laragon.exe'
        Start-Sleep -Seconds 8
    }
} else {
    Write-Host '[1/4] Apache dan MySQL sudah berjalan.' -ForegroundColor Green
}

if (-not (Get-Process httpd)) {
    $httpdExe = Get-ChildItem 'C:\laragon\bin\apache\httpd-*\bin\httpd.exe' | Select-Object -First 1 -ExpandProperty FullName
    if ($httpdExe) {
        Start-Process $httpdExe -WindowStyle Hidden
        Start-Sleep -Seconds 2
    }
}

if (-not (Get-Process mysqld)) {
    $mysqldExe = Get-ChildItem 'C:\laragon\bin\mysql\mysql-*\bin\mysqld.exe' | Select-Object -First 1 -ExpandProperty FullName
    if ($mysqldExe) {
        Start-Process $mysqldExe -WindowStyle Hidden
        Start-Sleep -Seconds 3
    }
}

$cfDir = if (Test-Path "$env:USERPROFILE\.cloudflared-annajah\config.yml") {
    "$env:USERPROFILE\.cloudflared-annajah"
} elseif (Test-Path 'C:\cloudflared\config.yml') {
    'C:\cloudflared'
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
    Write-Host '[2/4] Cloudflare Tunnel annajah-app sudah berjalan.' -ForegroundColor Green
} else {
    $task = Get-ScheduledTask -TaskName 'AnnajahCloudflareTunnel'
    if ($task) {
        Write-Host '[2/4] Menjalankan Cloudflare Tunnel via Scheduled Task...' -ForegroundColor Cyan
        Start-ScheduledTask -TaskName 'AnnajahCloudflareTunnel'
    } elseif (Test-Path $vbsPath) {
        Write-Host '[2/4] Menjalankan Cloudflare Tunnel via annajah-tunnel.vbs...' -ForegroundColor Cyan
        Start-Process 'C:\Windows\System32\wscript.exe' -ArgumentList "`"$vbsPath`""
    }
    Start-Sleep -Seconds 4
}

if (Test-Path $printScript) {
    $runningPrint = Get-CimInstance Win32_Process -Filter "Name='php.exe'" | Where-Object { $_.CommandLine -like '*print-server.php*' }
    if ($runningPrint) {
        Write-Host '[3/4] Print Server (port 9100) sudah berjalan.' -ForegroundColor Green
    } else {
        $printTask = Get-ScheduledTask -TaskName 'AnnajahPrintServer'
        if ($printTask) {
            Write-Host '[3/4] Menjalankan Print Server via Scheduled Task...' -ForegroundColor Cyan
            Start-ScheduledTask -TaskName 'AnnajahPrintServer'
        } elseif (Test-Path $printVbsPath) {
            Write-Host '[3/4] Menjalankan Print Server via print-server.vbs...' -ForegroundColor Cyan
            Start-Process 'C:\Windows\System32\wscript.exe' -ArgumentList "`"$printVbsPath`""
        }
        Start-Sleep -Seconds 2
    }
} else {
    Write-Host '[3/4] Folder print-server tidak ditemukan, dilewati.' -ForegroundColor Yellow
}

Write-Host '[4/4] Mengecek koneksi publik https://annajah-app.my.id/up ...' -ForegroundColor Cyan
try {
    $res = Invoke-WebRequest -Uri 'https://annajah-app.my.id/up' -UseBasicParsing -TimeoutSec 15
    Write-Host "[OK] Website AKTIF (HTTP $($res.StatusCode)) -> https://annajah-app.my.id" -ForegroundColor Green
} catch {
    Write-Host "[!] Belum merespons: $($_.Exception.Message)" -ForegroundColor Yellow
}
