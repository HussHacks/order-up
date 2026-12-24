@echo off
setlocal
cd /d "%~dp0"

if not exist "pubspec.yaml" (
  echo Error: run_on_pc_and_phone.bat must stay in the Flutter project folder.
  pause
  exit /b 1
)

where.exe flutter >nul 2>nul
if errorlevel 1 (
  if exist "C:\flutter\bin\flutter.bat" (
    set "FLUTTER=C:\flutter\bin\flutter.bat"
  ) else (
    echo Error: Flutter was not found on PATH or at C:\flutter\bin\flutter.bat.
    pause
    exit /b 1
  )
) else (
  set "FLUTTER=flutter"
)

for /f "usebackq delims=" %%P in (`powershell -NoProfile -Command "$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Any, 0); $listener.Start(); $port = $listener.LocalEndpoint.Port; $listener.Stop(); $port"`) do set "PORT=%%P"
if not defined PORT (
  echo Error: could not find an available port.
  pause
  exit /b 1
)

for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "$config = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway -and $_.IPv4Address } | Select-Object -First 1; if ($config) { $config.IPv4Address[0].IPAddress }"`) do set "PHONE_IP=%%I"
if not defined PHONE_IP set "PHONE_IP=YOUR_PC_WIFI_IP"

echo Starting the Flutter web server on port %PORT%...
start "Order Up Web Server" cmd /k "cd /d ""%~dp0"" && ""%FLUTTER%"" run -d web-server --web-hostname 0.0.0.0 --web-port %PORT%"

set /a WAIT_COUNT=0
:wait_for_server
powershell -NoProfile -Command "try { $response = Invoke-WebRequest -Uri 'http://127.0.0.1:%PORT%/' -TimeoutSec 2 -UseBasicParsing; if ($response.StatusCode -eq 200) { exit 0 } } catch {}; exit 1" >nul 2>nul
if not errorlevel 1 goto server_ready
set /a WAIT_COUNT+=1
if %WAIT_COUNT% GEQ 300 (
  echo Error: the app did not start within 10 minutes.
  echo Check the Order Up Web Server window for the Flutter error.
  pause
  exit /b 1
)
timeout /t 2 /nobreak >nul
goto wait_for_server

:server_ready
echo.
echo On this PC: http://127.0.0.1:%PORT%
echo On your phone, on the same Wi-Fi: http://%PHONE_IP%:%PORT%
echo.
start "" "http://127.0.0.1:%PORT%"
pause
