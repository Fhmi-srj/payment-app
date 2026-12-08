@echo off
title Status Server - Nurul Huda Payment (annajah-app.my.id)
echo ============================================================
echo   STATUS SERVER - NURUL HUDA PAYMENT (annajah-app.my.id)
echo ============================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\status-server.ps1"
