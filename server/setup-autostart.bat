@echo off
title Setup Autostart - Nurul Huda Payment (annajah-app.my.id)
echo ============================================================
echo   SETUP AUTOSTART TUNNEL - NURUL HUDA PAYMENT
echo ============================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\setup-autostart.ps1"
