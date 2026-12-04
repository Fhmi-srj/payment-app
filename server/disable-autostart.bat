@echo off
title Disable Autostart - Nurul Huda Payment (annajah-app.my.id)
echo ============================================================
echo   DISABLE AUTOSTART TUNNEL - NURUL HUDA PAYMENT
echo ============================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\disable-autostart.ps1"
