@echo off
REM Ngrok Startup Script for ZMIS Backend
REM This script starts ngrok tunnel for the Flask backend

echo ========================================
echo Starting Ngrok for ZMIS Backend
echo ========================================
echo.

REM Check if ngrok is installed
where ngrok >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: ngrok is not installed or not in PATH
    echo.
    echo Please install ngrok:
    echo 1. Download from: https://ngrok.com/download
    echo 2. Extract ngrok.exe to a folder
    echo 3. Add the folder to your PATH or place ngrok.exe in this directory
    echo 4. Sign up at ngrok.com and get your auth token
    echo 5. Run: ngrok config add-authtoken YOUR_TOKEN
    echo.
    pause
    exit /b 1
)

echo Ngrok found! Starting tunnel on port 5000...
echo.
echo IMPORTANT: Make sure your backend is running on port 5000
echo Run 'python start.py' in another terminal if not already running
echo.
echo Press Ctrl+C to stop ngrok
echo ========================================
echo.

ngrok http 5000
