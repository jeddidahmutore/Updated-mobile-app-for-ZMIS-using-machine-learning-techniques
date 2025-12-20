@echo off
REM ============================================================================
REM ZMIS Backend Dependencies Installation Script for Windows
REM ============================================================================
REM This script installs all backend and ML dependencies for the ZMIS project
REM Author: ZMIS Development Team
REM ============================================================================

echo.
echo ============================================================================
echo ZMIS - Zambia Mining Intelligence System
echo Backend Dependencies Installation Script (Windows)
echo ============================================================================
echo.

REM Check if Python is installed
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python is not installed or not in PATH
    echo Please install Python 3.8 or higher from https://www.python.org/downloads/
    pause
    exit /b 1
)

echo [OK] Python is installed
python --version
echo.

REM Check if pip is installed
pip --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] pip is not installed
    echo Installing pip...
    python -m ensurepip --upgrade
)

echo [OK] pip is installed
pip --version
echo.

REM Upgrade pip to latest version
echo ============================================================================
echo Step 1: Upgrading pip to latest version
echo ============================================================================
python -m pip install --upgrade pip
echo.

REM Navigate to backend directory
cd /d "%~dp0backend"
if %errorlevel% neq 0 (
    echo [ERROR] Could not navigate to backend directory
    pause
    exit /b 1
)

echo [OK] Changed to backend directory: %CD%
echo.

REM Create virtual environment if it doesn't exist
if not exist "venv" (
    echo ============================================================================
    echo Step 2: Creating Python virtual environment
    echo ============================================================================
    python -m venv venv
    if %errorlevel% neq 0 (
        echo [ERROR] Failed to create virtual environment
        pause
        exit /b 1
    )
    echo [OK] Virtual environment created successfully
) else (
    echo [OK] Virtual environment already exists
)
echo.

REM Activate virtual environment
echo ============================================================================
echo Step 3: Activating virtual environment
echo ============================================================================
call venv\Scripts\activate.bat
if %errorlevel% neq 0 (
    echo [ERROR] Failed to activate virtual environment
    pause
    exit /b 1
)
echo [OK] Virtual environment activated
echo.

REM Upgrade pip in virtual environment
echo ============================================================================
echo Step 4: Upgrading pip in virtual environment
echo ============================================================================
python -m pip install --upgrade pip setuptools wheel
echo.

REM Install main backend dependencies
echo ============================================================================
echo Step 5: Installing main backend dependencies
echo ============================================================================
echo Installing from: %CD%\requirements.txt
pip install -r requirements.txt
if %errorlevel% neq 0 (
    echo [WARNING] Some dependencies from requirements.txt failed to install
)
echo.

REM Install additional ML dependencies not in main requirements.txt
echo ============================================================================
echo Step 6: Installing additional ML libraries
echo ============================================================================
echo Installing XGBoost...
pip install xgboost
echo Installing LightGBM...
pip install lightgbm
echo Installing CatBoost...
pip install catboost
echo Installing imbalanced-learn (SMOTE)...
pip install imbalanced-learn
echo Installing SHAP (model explainability)...
pip install shap
echo Installing NetworkX (fraud pattern analysis)...
pip install networkx python-louvain
echo Installing visualization libraries...
pip install matplotlib seaborn plotly
echo Installing additional utilities...
pip install joblib openpyxl psutil requests
echo Installing testing frameworks...
pip install pytest pytest-cov
echo.

REM Install predictive analytics dependencies
echo ============================================================================
echo Step 7: Installing predictive analytics dependencies
echo ============================================================================
if exist "predictive_analytics\requirements.txt" (
    echo Installing from: %CD%\predictive_analytics\requirements.txt
    pip install -r predictive_analytics\requirements.txt
    if %errorlevel% neq 0 (
        echo [WARNING] Some predictive analytics dependencies failed to install
    )
) else (
    echo [WARNING] predictive_analytics\requirements.txt not found, skipping
)
echo.

REM Install ZRA Tax Refund dependencies
echo ============================================================================
echo Step 8: Installing ZRA Tax Refund ML dependencies
echo ============================================================================
if exist "predictive_analytics\ZRA Tax Refund NEW\requirements.txt" (
    echo Installing from: %CD%\predictive_analytics\ZRA Tax Refund NEW\requirements.txt
    pip install -r "predictive_analytics\ZRA Tax Refund NEW\requirements.txt"
    if %errorlevel% neq 0 (
        echo [WARNING] Some ZRA Tax Refund dependencies failed to install
    )
) else (
    echo [WARNING] ZRA Tax Refund requirements.txt not found, skipping
)
echo.

REM Verify critical packages are installed
echo ============================================================================
echo Step 9: Verifying critical package installations
echo ============================================================================
echo.
echo Checking Flask...
pip show Flask >nul 2>&1 && echo [OK] Flask installed || echo [ERROR] Flask not installed

echo Checking scikit-learn...
pip show scikit-learn >nul 2>&1 && echo [OK] scikit-learn installed || echo [ERROR] scikit-learn not installed

echo Checking pandas...
pip show pandas >nul 2>&1 && echo [OK] pandas installed || echo [ERROR] pandas not installed

echo Checking numpy...
pip show numpy >nul 2>&1 && echo [OK] numpy installed || echo [ERROR] numpy not installed

echo Checking XGBoost...
pip show xgboost >nul 2>&1 && echo [OK] xgboost installed || echo [ERROR] xgboost not installed

echo Checking LightGBM...
pip show lightgbm >nul 2>&1 && echo [OK] lightgbm installed || echo [ERROR] lightgbm not installed

echo Checking imbalanced-learn...
pip show imbalanced-learn >nul 2>&1 && echo [OK] imbalanced-learn installed || echo [ERROR] imbalanced-learn not installed

echo Checking psycopg2-binary...
pip show psycopg2-binary >nul 2>&1 && echo [OK] psycopg2-binary installed || echo [ERROR] psycopg2-binary not installed

echo Checking Flask-JWT-Extended...
pip show Flask-JWT-Extended >nul 2>&1 && echo [OK] Flask-JWT-Extended installed || echo [ERROR] Flask-JWT-Extended not installed

echo.

REM Display installed packages
echo ============================================================================
echo Step 10: Listing all installed packages
echo ============================================================================
pip list
echo.

REM Create installation summary
echo ============================================================================
echo INSTALLATION SUMMARY
echo ============================================================================
echo Installation completed!
echo.
echo Virtual environment location: %CD%\venv
echo Python version:
python --version
echo.
echo To activate the virtual environment in the future, run:
echo    backend\venv\Scripts\activate.bat
echo.
echo To deactivate the virtual environment, run:
echo    deactivate
echo.
echo Next steps:
echo 1. Configure your .env file in the backend directory
echo 2. Set up PostgreSQL database
echo 3. Run database migrations
echo 4. Start the Flask application
echo.
echo ============================================================================

pause
