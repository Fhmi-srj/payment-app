$ErrorActionPreference = 'Stop'

$serverDir    = Split-Path -Parent $PSScriptRoot
$projectDir   = Split-Path -Parent $serverDir
$vbsPath      = Join-Path $serverDir 'annajah-tunnel.vbs'
$printVbsPath = Join-Path $serverDir 'print-server.vbs'
$printScript  = Join-Path $projectDir 'print-server\print-server.php'

if (-not (Test-Path $vbsPath)) {
    Write-Host "[X] $vbsPath tidak ditemukan." -ForegroundColor Red
    exit 1
}

$cfExe = @('C:\Program Files (x86)\cloudflared\cloudflared.exe', 'C:\Program Files\cloudflared\cloudflared.exe') | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $cfExe) {
    $cmd = Get-Command cloudflared -ErrorAction SilentlyContinue
    if ($cmd) { $cfExe = $cmd.Source }
}
if (-not $cfExe) {
    Write-Host '[X] cloudflared.exe tidak ditemukan. Install dulu dengan: winget install Cloudflare.cloudflared' -ForegroundColor Red
    exit 1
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
    Write-Host '[X] config.yml tidak ditemukan di %USERPROFILE%\.cloudflared-annajah atau C:\cloudflared' -ForegroundColor Red
    exit 1
}

$action   = New-ScheduledTaskAction -Execute 'C:\Windows\System32\wscript.exe' -Argument "`"$vbsPath`""
$trigger  = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Seconds 0)

$existingProcs = Get-CimInstance Win32_Process -Filter "Name='cloudflared.exe'" | Where-Object { $_.CommandLine -like "*$cfDir*" }
foreach ($p in $existingProcs) {
    Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue
}

Register-ScheduledTask -TaskName 'AnnajahCloudflareTunnel' -Action $action -Trigger $trigger -Settings $settings -Force | Out-Null
Start-ScheduledTask -TaskName 'AnnajahCloudflareTunnel'

Write-Host "[OK] Autostart task 'AnnajahCloudflareTunnel' dipasang untuk $env:USERDOMAIN\$env:USERNAME" -ForegroundColor Green
Write-Host "[OK] Launcher : $vbsPath" -ForegroundColor Green
Write-Host "[OK] Config   : $cfDir\config.yml" -ForegroundColor Green

if ((Test-Path $printScript) -and (Test-Path $printVbsPath)) {
    $existingPrint = Get-CimInstance Win32_Process -Filter "Name='php.exe'" | Where-Object { $_.CommandLine -like '*print-server.php*' }
    foreach ($p in $existingPrint) {
        Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue
    }

    $printAction  = New-ScheduledTaskAction -Execute 'C:\Windows\System32\wscript.exe' -Argument "`"$printVbsPath`""
    $printTrigger = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
    Register-ScheduledTask -TaskName 'AnnajahPrintServer' -Action $printAction -Trigger $printTrigger -Settings $settings -Force | Out-Null
    Start-ScheduledTask -TaskName 'AnnajahPrintServer'
    Write-Host "[OK] Autostart task 'AnnajahPrintServer' dipasang (port 9100, printer POS58)" -ForegroundColor Green
    Write-Host "[OK] Launcher : $printVbsPath" -ForegroundColor Green
} else {
    Write-Host '[!] print-server.php / print-server.vbs tidak ditemukan, autostart Print Server dilewati.' -ForegroundColor Yellow
}
