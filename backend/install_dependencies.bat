@echo off
REM ========================================
REM ZMIS Backend - Dependency Installation
REM ========================================
echo.
echo ====================================
echo ZMIS Backend Dependency Installer
echo ====================================
echo.

REM Check if Python is installed
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python is not installed or not in PATH!
    echo.
    echo Please install Python 3.8+ from https://www.python.org/downloads/
    echo Make sure to check "Add Python to PATH" during installation!
    pause
    exit /b 1
)

echo [1/5] Python version:
python --version
echo.

REM Check if PostgreSQL is installed
echo [2/5] Checking PostgreSQL...
where psql >nul 2>&1
if errorlevel 1 (
    echo WARNING: PostgreSQL not found in PATH!
    echo Please install PostgreSQL 12+ from https://www.postgresql.org/download/windows/
    echo.
) else (
    echo PostgreSQL found!
    psql --version
)
echo.

REM Create virtual environment
echo [3/5] Creating virtual environment...
if exist venv (
    echo Virtual environment already exists. Skipping...
) else (
    python -m venv venv
    echo Virtual environment created!
)
echo.

REM Activate virtual environment and install dependencies
echo [4/5] Installing Python dependencies...
call venv\Scripts\activate.bat
python -m pip install --upgrade pip
pip install -r requirements.txt
echo.

REM Check if .env file exists
echo [5/5] Checking configuration...
if exist .env (
    echo Configuration file (.env) found!
) else (
    echo WARNING: .env file not found!
    echo Please create .env file with your database credentials.
    echo See .env.example for reference.
)
echo.

echo ====================================
echo Installation Complete!
echo ====================================
echo.
echo Next steps:
echo 1. Configure your .env file with database credentials
echo 2. Run start_backend.bat to start the server
echo.
pause
