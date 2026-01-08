@echo off
REM Batch script to run Docsify locally
REM MFA TOTP Documentation

set PORT=3000
set URL=http://localhost:%PORT%

echo.
echo ======================================
echo    MFA TOTP Documentation Server
echo ======================================
echo.

REM Try docsify-cli first
where docsify >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo Starting with docsify-cli...
    echo URL: %URL%
    echo.
    docsify serve . --port %PORT%
    goto :end
)

REM Try Python
where python >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo Starting with Python HTTP server...
    echo URL: %URL%
    echo.
    python -m http.server %PORT%
    goto :end
)

REM Try npx
where npx >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo Starting with npx http-server...
    echo URL: %URL%
    echo.
    npx http-server -p %PORT%
    goto :end
)

REM No server found
echo No suitable server found!
echo.
echo Please install one of the following:
echo   1. npm install -g docsify-cli
echo   2. Python (python.org)
echo   3. Node.js (nodejs.org)
echo.
echo Or open index.html directly in your browser.
echo.
start index.html

:end
