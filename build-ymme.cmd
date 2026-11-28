@echo off
REM Build YMM4MinecraftAvatar .ymme package (wrapper for build-ymme.ps1)
where pwsh >nul 2>nul
if %errorlevel%==0 (
    pwsh -NoProfile -ExecutionPolicy Bypass -File "%~dp0build-ymme.ps1" %*
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build-ymme.ps1" %*
)
pause
