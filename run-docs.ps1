# PowerShell script to run Docsify locally
# MFA TOTP Documentation

$port = 3000
$url = "http://localhost:$port"

Write-Host ""
Write-Host "======================================" -ForegroundColor Cyan
Write-Host "   MFA TOTP Documentation Server" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Try docsify-cli first
if (Get-Command docsify -ErrorAction SilentlyContinue) {
    Write-Host "Starting with docsify-cli..." -ForegroundColor Green
    Write-Host "URL: $url" -ForegroundColor Yellow
    Write-Host ""
    docsify serve . --port $port
}
# Try Python
elseif (Get-Command python -ErrorAction SilentlyContinue) {
    Write-Host "Starting with Python HTTP server..." -ForegroundColor Green
    Write-Host "URL: $url" -ForegroundColor Yellow
    Write-Host ""
    python -m http.server $port
}
# Try Python3
elseif (Get-Command python3 -ErrorAction SilentlyContinue) {
    Write-Host "Starting with Python3 HTTP server..." -ForegroundColor Green
    Write-Host "URL: $url" -ForegroundColor Yellow
    Write-Host ""
    python3 -m http.server $port
}
# Try Node.js http-server
elseif (Get-Command npx -ErrorAction SilentlyContinue) {
    Write-Host "Starting with npx http-server..." -ForegroundColor Green
    Write-Host "URL: $url" -ForegroundColor Yellow
    Write-Host ""
    npx http-server -p $port
}
else {
    Write-Host "No suitable server found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install one of the following:" -ForegroundColor Yellow
    Write-Host "  1. npm install -g docsify-cli" -ForegroundColor White
    Write-Host "  2. Python (python.org)" -ForegroundColor White
    Write-Host "  3. Node.js (nodejs.org)" -ForegroundColor White
    Write-Host ""
    Write-Host "Or open index.html directly in your browser." -ForegroundColor Cyan
    Write-Host ""

    # Open in default browser
    Start-Process "index.html"
}
