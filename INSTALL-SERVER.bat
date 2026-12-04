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

set "SERVER_URL=https://piston-data.mojang.com/v1/objects/33680f5f2ac32864d6d7cf5e56a705fdb3e05f4c/server.jar"
set "EXPECTED_SHA1=33680f5f2ac32864d6d7cf5e56a705fdb3e05f4c"

if not exist "server.jar" (
  echo Downloading the official Mojang 26.3 server...
  powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Invoke-WebRequest -Uri '%SERVER_URL%' -OutFile 'server.jar' -UseBasicParsing } catch { Write-Host $_; exit 1 }"
  if errorlevel 1 (
    echo ERROR: Download failed. Check your internet connection and try again.
    pause
    exit /b 1
  )
)

echo Verifying server.jar...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$actual=(Get-FileHash -LiteralPath 'server.jar' -Algorithm SHA1).Hash.ToLower(); if ($actual -ne '%EXPECTED_SHA1%') { Write-Host 'Checksum mismatch. The file will be deleted.'; Remove-Item -LiteralPath 'server.jar' -Force; exit 1 } else { Write-Host 'SHA-1 verified.' }"
if errorlevel 1 (
  echo ERROR: The server file did not pass verification.
  pause
  exit /b 1
)

if not exist "server.properties" (
  >"server.properties" echo # Minecraft 26.3 server settings
  >>"server.properties" echo server-port=25565
  >>"server.properties" echo server-ip=
  >>"server.properties" echo online-mode=true
  >>"server.properties" echo white-list=true
  >>"server.properties" echo enforce-whitelist=true
  >>"server.properties" echo enable-rcon=false
  >>"server.properties" echo enable-query=false
  >>"server.properties" echo max-players=5
  >>"server.properties" echo motd=Private Minecraft 26.3 Server
  >>"server.properties" echo view-distance=8
  >>"server.properties" echo simulation-distance=6
  >>"server.properties" echo difficulty=normal
  >>"server.properties" echo gamemode=survival
  >>"server.properties" echo pvp=true
  >>"server.properties" echo spawn-protection=16
)

if not exist "eula.txt" goto :askEula
goto :eulaDone

:askEula
echo.
echo Minecraft EULA:
echo https://www.minecraft.net/eula
echo.
echo Read the EULA before continuing.
set /p "ACCEPT=Do you agree to the Minecraft EULA? Type Y to accept: "
if /i not "%ACCEPT%"=="Y" (
  echo EULA not accepted. Nothing will be started.
  pause
  exit /b 0
)
>"eula.txt" echo eula=true

:eulaDone
echo.
echo Install complete.
echo Keep whitelist enabled. Add your friend's Java username in the server console:
echo whitelist add FRIENDS_JAVA_USERNAME
echo.
echo Run START-SERVER.bat when ready.
pause
exit /b 0

:badJava
echo.
echo ERROR: Minecraft 26.3 requires Java 25 or newer.
echo Install Temurin 25 or newer, then run this again.
pause
exit /b 1
