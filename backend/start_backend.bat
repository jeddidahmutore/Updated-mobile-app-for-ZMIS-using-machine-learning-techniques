@echo off
REM ========================================
REM ZMIS Backend - Startup Script
REM ========================================
echo.
echo ====================================
echo Starting ZMIS Backend Server
echo ====================================
echo.

REM Check if virtual environment exists
if not exist venv (
    echo ERROR: Virtual environment not found!
    echo Please run install_dependencies.bat first.
    pause
    exit /b 1
)

REM Check if .env file exists
if not exist .env (
    echo ERROR: .env file not found!
    echo Please create .env file with your database credentials.
    echo See .env.example for reference.
    pause
    exit /b 1
)

REM Activate virtual environment
call venv\Scripts\activate.bat

REM Start the Flask backend
echo Starting Flask backend on http://localhost:5000
echo.
echo Press Ctrl+C to stop the server
echo.
python app.py

pause
