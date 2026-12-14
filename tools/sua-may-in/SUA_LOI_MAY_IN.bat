@echo off
title Sua loi may in nhanh - Universal Safe
setlocal

set "SCRIPT_DIR=%~dp0"
set "PS_SCRIPT=%SCRIPT_DIR%SuaLoiMayIn.ps1"

if not exist "%PS_SCRIPT%" (
    echo [LOI] Khong tim thay "%PS_SCRIPT%".
    pause
    exit /b 1
)

net session >nul 2>&1
if %errorLevel% neq 0 (
    set "ELEV_SCRIPT=%PS_SCRIPT%"
    powershell -NoProfile -Command "Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File', $env:ELEV_SCRIPT) -Verb RunAs"
    exit /b
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%" %*
set "RC=%errorLevel%"
echo.
pause
exit /b %RC%
