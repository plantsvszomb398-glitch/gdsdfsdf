@echo off
setlocal
title Minecraft Java 26.3 Server
cd /d "%~dp0"

if not exist "server.jar" (
  echo server.jar is missing. Run INSTALL-SERVER.bat first.
  pause
  exit /b 1
)

if not exist "eula.txt" (
  echo EULA has not been accepted. Run INSTALL-SERVER.bat first.
  pause
  exit /b 1
)

findstr /i /x "eula=true" "eula.txt" >nul
if errorlevel 1 (
  echo EULA is not accepted. Read https://www.minecraft.net/eula
  echo Then run INSTALL-SERVER.bat and accept if you agree.
  pause
  exit /b 1
)

echo Starting Minecraft 26.3...
echo Type "stop" in this window to safely shut down the server.
echo.
java -Xms1G -Xmx2G -jar server.jar nogui

echo.
echo Server stopped.
pause
