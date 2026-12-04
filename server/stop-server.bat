@echo off
title Stop Server - Nurul Huda Payment (annajah-app.my.id)
echo ============================================================
echo   STOP SERVER - NURUL HUDA PAYMENT (annajah-app.my.id)
echo ============================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\stop-server.ps1"
