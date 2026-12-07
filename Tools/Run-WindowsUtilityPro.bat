@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0WindowsUtilityPro.ps1"
if errorlevel 1 (
    echo.
    echo Windows Utility Pro stopped with an error.
    pause
)
endlocal
