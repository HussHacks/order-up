@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"

echo ==========================================
echo   Order Up - Flutter Web Server
echo ==========================================
echo.

REM Check if Flutter is available
where flutter >nul 2>nul
if errorlevel 1 (
    echo Error: Flutter is not installed or not on your PATH.
    echo Please install Flutter and add it to your PATH, then try again.
    echo.
    pause
    exit /b 1
)

echo [1/4] Flutter found. Starting web server...
echo.

REM Start Flutter web server on port 8080 in a new window
start "Order Up Server" cmd /k "flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080"

REM Wait for the server to be ready (up to 10 minutes)
echo [2/4] Waiting for server to start (this may take a few minutes on first run)...
set /a count=0
:waitloop
timeout /t 5 /nobreak >nul
set /a count+=1

REM Check if the server is responding
powershell -NoProfile -Command "try { $r = Invoke-WebRequest -Uri 'http://127.0.0.1:8080/' -TimeoutSec 3 -UseBasicParsing; if ($r.StatusCode -eq 200) { exit 0 } } catch {}; exit 1" >nul 2>nul
if errorlevel 0 goto serverready

if %count% GEQ 120 goto timeout
goto waitloop

:serverready
echo.
echo [3/4] Server is running!
echo.
echo On this PC: http://127.0.0.1:8080
echo.
REM Get the PC's WiFi IP address for phone access
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr "IPv4"') do set "IP=%%a"
set "IP=!IP: =!"
if not defined IP set "IP=YOUR_WIFI_IP"
echo On your phone (same WiFi): http://!IP!:8080
echo.
echo [4/4] Opening app in your browser...
start "" "http://127.0.0.1:8080"
echo.
echo The server window will stay open. Close it when you are done.
pause
goto end

:timeout
echo.
echo Error: Server did not start within 10 minutes.
echo Check the "Order Up Server" window for errors.
pause

:end
endlocal