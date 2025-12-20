# Ngrok Startup Script for ZMIS Backend (PowerShell)
# This script starts ngrok tunnel for the Flask backend

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Starting Ngrok for ZMIS Backend" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if ngrok is installed
$ngrokInstalled = Get-Command ngrok -ErrorAction SilentlyContinue

if (-not $ngrokInstalled) {
    Write-Host "ERROR: ngrok is not installed or not in PATH" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please install ngrok:" -ForegroundColor Yellow
    Write-Host "1. Download from: https://ngrok.com/download" -ForegroundColor Yellow
    Write-Host "2. Extract ngrok.exe to a folder" -ForegroundColor Yellow
    Write-Host "3. Add the folder to your PATH or place ngrok.exe in this directory" -ForegroundColor Yellow
    Write-Host "4. Sign up at ngrok.com and get your auth token" -ForegroundColor Yellow
    Write-Host "5. Run: ngrok config add-authtoken YOUR_TOKEN" -ForegroundColor Yellow
    Write-Host ""
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "Ngrok found! Starting tunnel on port 5000..." -ForegroundColor Green
Write-Host ""
Write-Host "IMPORTANT: Make sure your backend is running on port 5000" -ForegroundColor Yellow
Write-Host "Run 'python start.py' in another terminal if not already running" -ForegroundColor Yellow
Write-Host ""
Write-Host "Press Ctrl+C to stop ngrok" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Start ngrok
ngrok http 5000
