@echo off
setlocal
title Minecraft 26.3 Server Installer
cd /d "%~dp0"

echo.
echo ==========================================
echo   MINECRAFT JAVA 26.3 - SERVER INSTALLER
echo ==========================================
echo.

where java >nul 2>nul
if errorlevel 1 (
  echo ERROR: Java was not found. Install Java 25 or newer, then run this again.
  pause
  exit /b 1
)

for /f "tokens=3" %%V in ('java -version 2^>^&1 ^| findstr /i "version"') do set "JAVA_VERSION=%%~V"
for /f "tokens=1 delims=." %%M in ("%JAVA_VERSION%") do set "JAVA_MAJOR=%%M"
echo Detected Java: %JAVA_VERSION%
if not defined JAVA_MAJOR goto :badJava
if %JAVA_MAJOR% LSS 25 goto :badJava

if not exist "INSTALL-SERVER.ps1" (
  echo ERROR: INSTALL-SERVER.ps1 is missing. Download the complete repository ZIP again.
  pause
  exit /b 1
)

echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0INSTALL-SERVER.ps1"
if errorlevel 1 (
  echo.
  echo INSTALLATION FAILED. Read the error above, then try again.
  pause
  exit /b 1
)

echo.
pause
exit /b 0

:badJava
echo.
echo ERROR: Minecraft 26.3 requires Java 25 or newer.
echo Install Temurin 25 or newer, then run this again.
pause
exit /b 1
