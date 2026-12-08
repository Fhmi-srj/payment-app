@echo off
title Print Server - Struk Pembayaran POS58
color 0A

echo.
echo  ============================================
echo   PRINT SERVER - Struk Pembayaran POS58
echo  ============================================
echo.
echo  Memulai print server di port 9100...
echo  Printer: POS58
echo.
echo  Jangan tutup jendela ini selama print
echo  server masih dibutuhkan.
echo.
echo  Tekan Ctrl+C untuk berhenti.
echo  ============================================
echo.

REM Cek apakah PHP ada di PATH
where php >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [ERROR] PHP tidak ditemukan di PATH!
    echo.
    echo  Solusi:
    echo  1. Install PHP dan tambahkan ke PATH, atau
    echo  2. Edit file ini, ganti "php" dengan path lengkap.
    echo     Contoh: C:\laragon\bin\php\php-8.2\php.exe
    echo.
    pause
    exit /b 1
)

REM Jalankan print server
php "%~dp0print-server.php" --port=9100 --printer=POS58

echo.
echo  Print server berhenti.
pause
