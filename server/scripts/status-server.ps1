$ErrorActionPreference = 'SilentlyContinue'

$mysqld  = Get-Process mysqld
$httpd   = Get-Process httpd
$laragon = Get-Process laragon

$cfDir = if (Test-Path "$env:USERPROFILE\.cloudflared-annajah\config.yml") {
    "$env:USERPROFILE\.cloudflared-annajah"
} elseif (Test-Path 'C:\cloudflared\config.yml') {
    'C:\cloudared'
} else {
    "$env:USERPROFILE\.cloudflared-annajah"
}

$cfProc    = Get-CimInstance Win32_Process -Filter "Name='cloudflared.exe'" | Where-Object { $_.CommandLine -like "*$cfDir*" }
$printProc = Get-CimInstance Win32_Process -Filter "Name='php.exe'" | Where-Object { $_.CommandLine -like '*print-server.php*' }
$task      = Get-ScheduledTask -TaskName 'AnnajahCloudflareTunnel'
$printTask = Get-ScheduledTask -TaskName 'AnnajahPrintServer'

Write-Host ('Laragon GUI      : ' + ($(if ($laragon)   { 'RUNNING (PID: ' + ($laragon.Id -join ', ') + ')' } else { 'TIDAK AKTIF (Opsional)' }))) -ForegroundColor $(if ($laragon) {'Green'} else {'Yellow'})
Write-Host ('MySQL (3306)     : ' + ($(if ($mysqld)    { 'RUNNING (PID: ' + ($mysqld.Id -join ', ')  + ')' } else { 'STOPPED' }))) -ForegroundColor $(if ($mysqld)  {'Green'} else {'Red'})
Write-Host ('Apache (80)      : ' + ($(if ($httpd)     { 'RUNNING (PID: ' + ($httpd.Id -join ', ')   + ')' } else { 'STOPPED' }))) -ForegroundColor $(if ($httpd)   {'Green'} else {'Red'})
Write-Host ('Tunnel annajah   : ' + ($(if ($cfProc)    { 'RUNNING (PID: ' + ($cfProc.ProcessId -join ', ') + ')' } else { 'STOPPED' }))) -ForegroundColor $(if ($cfProc) {'Green'} else {'Red'})
Write-Host ('Print Server     : ' + ($(if ($printProc) { 'RUNNING (PID: ' + ($printProc.ProcessId -join ', ') + ')' } else { 'STOPPED' }))) -ForegroundColor $(if ($printProc) {'Green'} else {'Red'})
Write-Host ('Autostart Tunnel : ' + ($(if ($task)      { $task.State.ToString() + ' (AtLogon)' } else { 'BELUM TERPASANG' }))) -ForegroundColor $(if ($task) {'Green'} else {'Yellow'})
Write-Host ('Autostart Print  : ' + ($(if ($printTask) { $printTask.State.ToString() + ' (AtLogon)' } else { 'BELUM TERPASANG' }))) -ForegroundColor $(if ($printTask) {'Green'} else {'Yellow'})

Write-Host ''
Write-Host '--- Cek Endpoint Lokal (Apache) ---' -ForegroundColor Cyan
try {
    $rLocal = Invoke-WebRequest -Uri 'http://127.0.0.1/up' -Headers @{ Host = 'annajah-app.my.id' } -UseBasicParsing -TimeoutSec 5
    Write-Host "Lokal (/up)      : HTTP $($rLocal.StatusCode) OK" -ForegroundColor Green
} catch {
    Write-Host "Lokal (/up)      : GAGAL ($($_.Exception.Message))" -ForegroundColor Red
}

Write-Host '--- Cek Print Server Lokal (9100) ---' -ForegroundColor Cyan
try {
    $rPrint = Invoke-WebRequest -Uri 'http://127.0.0.1:9100/status' -UseBasicParsing -TimeoutSec 5
    $pJson  = $rPrint.Content | ConvertFrom-Json
    Write-Host "Print (/status)  : HTTP $($rPrint.StatusCode) - $($pJson.message) [Printer: $($pJson.printer), Status: $($pJson.printer_status)]" -ForegroundColor Green
} catch {
    Write-Host "Print (/status)  : TIDAK AKTIF ($($_.Exception.Message))" -ForegroundColor Yellow
}

Write-Host '--- Cek Endpoint Publik (Cloudflare) ---' -ForegroundColor Cyan
try {
    $rPub = Invoke-WebRequest -Uri 'https://annajah-app.my.id/up' -UseBasicParsing -TimeoutSec 10
    Write-Host "Publik (/up)     : HTTP $($rPub.StatusCode) OK -> https://annajah-app.my.id" -ForegroundColor Green
} catch {
    Write-Host "Publik (/up)     : GAGAL ($($_.Exception.Message))" -ForegroundColor Red
}

if (Test-Path "$cfDir\tunnel.log") {
    Write-Host ''
    Write-Host '--- Log Terakhir Tunnel ---' -ForegroundColor Cyan
    Get-Content "$cfDir\tunnel.log" -Tail 5
}
