# ============================================================================
# ZMIS Backend Dependencies Installation Script for Windows (PowerShell)
# ============================================================================
# This script installs all backend and ML dependencies for the ZMIS project
# Author: ZMIS Development Team
# ============================================================================

Write-Host ""
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "ZMIS - Zambia Mining Intelligence System" -ForegroundColor Cyan
Write-Host "Backend Dependencies Installation Script (PowerShell)" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host ""

# Check if Python is installed
Write-Host "Checking for Python installation..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    Write-Host "[OK] Python is installed: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Python is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install Python 3.8 or higher from https://www.python.org/downloads/" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""

# Check if pip is installed
Write-Host "Checking for pip installation..." -ForegroundColor Yellow
try {
    $pipVersion = pip --version 2>&1
    Write-Host "[OK] pip is installed: $pipVersion" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] pip is not installed" -ForegroundColor Red
    Write-Host "Installing pip..." -ForegroundColor Yellow
    python -m ensurepip --upgrade
}

Write-Host ""

# Upgrade pip to latest version
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "Step 1: Upgrading pip to latest version" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan
python -m pip install --upgrade pip
Write-Host ""

# Navigate to backend directory
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$backendPath = Join-Path $scriptPath "backend"

if (Test-Path $backendPath) {
    Set-Location $backendPath
    Write-Host "[OK] Changed to backend directory: $backendPath" -ForegroundColor Green
} else {
    Write-Host "[ERROR] Backend directory not found: $backendPath" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""

# Create virtual environment if it doesn't exist
$venvPath = Join-Path $backendPath "venv"
if (-not (Test-Path $venvPath)) {
    Write-Host "============================================================================" -ForegroundColor Cyan
    Write-Host "Step 2: Creating Python virtual environment" -ForegroundColor Cyan
    Write-Host "============================================================================" -ForegroundColor Cyan
    python -m venv venv
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Failed to create virtual environment" -ForegroundColor Red
        Read-Host "Press Enter to exit"
        exit 1
    }
    Write-Host "[OK] Virtual environment created successfully" -ForegroundColor Green
} else {
    Write-Host "[OK] Virtual environment already exists" -ForegroundColor Green
}

Write-Host ""

# Activate virtual environment
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "Step 3: Activating virtual environment" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan

$activateScript = Join-Path $venvPath "Scripts\Activate.ps1"
if (Test-Path $activateScript) {
    & $activateScript
    Write-Host "[OK] Virtual environment activated" -ForegroundColor Green
} else {
    Write-Host "[ERROR] Could not find activation script" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""

# Upgrade pip in virtual environment
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "Step 4: Upgrading pip in virtual environment" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan
python -m pip install --upgrade pip setuptools wheel
Write-Host ""

# Install main backend dependencies
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "Step 5: Installing main backend dependencies" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan

$requirementsPath = Join-Path $backendPath "requirements.txt"
if (Test-Path $requirementsPath) {
    Write-Host "Installing from: $requirementsPath" -ForegroundColor Yellow
    pip install -r $requirementsPath
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[WARNING] Some dependencies from requirements.txt failed to install" -ForegroundColor Yellow
    }
} else {
    Write-Host "[WARNING] requirements.txt not found" -ForegroundColor Yellow
}

Write-Host ""

# Install additional ML dependencies
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "Step 6: Installing additional ML libraries" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan

$mlPackages = @(
    "xgboost",
    "lightgbm",
    "catboost",
    "imbalanced-learn",
    "shap",
    "networkx",
    "python-louvain",
    "matplotlib",
    "seaborn",
    "plotly",
    "joblib",
    "openpyxl",
    "psutil",
    "requests",
    "pytest",
    "pytest-cov"
)

foreach ($package in $mlPackages) {
    Write-Host "Installing $package..." -ForegroundColor Yellow
    pip install $package
}

Write-Host ""

# Install predictive analytics dependencies
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "Step 7: Installing predictive analytics dependencies" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan

$predAnalyticsReq = Join-Path $backendPath "predictive_analytics\requirements.txt"
if (Test-Path $predAnalyticsReq) {
    Write-Host "Installing from: $predAnalyticsReq" -ForegroundColor Yellow
    pip install -r $predAnalyticsReq
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[WARNING] Some predictive analytics dependencies failed to install" -ForegroundColor Yellow
    }
} else {
    Write-Host "[WARNING] Predictive analytics requirements.txt not found, skipping" -ForegroundColor Yellow
}

Write-Host ""

# Install ZRA Tax Refund dependencies
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "Step 8: Installing ZRA Tax Refund ML dependencies" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan

$zraReq = Join-Path $backendPath "predictive_analytics\ZRA Tax Refund NEW\requirements.txt"
if (Test-Path $zraReq) {
    Write-Host "Installing from: $zraReq" -ForegroundColor Yellow
    pip install -r $zraReq
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[WARNING] Some ZRA Tax Refund dependencies failed to install" -ForegroundColor Yellow
    }
} else {
    Write-Host "[WARNING] ZRA Tax Refund requirements.txt not found, skipping" -ForegroundColor Yellow
}

Write-Host ""

# Verify critical packages
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "Step 9: Verifying critical package installations" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host ""

$criticalPackages = @(
    "Flask",
    "scikit-learn",
    "pandas",
    "numpy",
    "xgboost",
    "lightgbm",
    "imbalanced-learn",
    "psycopg2-binary",
    "Flask-JWT-Extended"
)

foreach ($package in $criticalPackages) {
    $checkResult = pip show $package 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] $package installed" -ForegroundColor Green
    } else {
        Write-Host "[ERROR] $package not installed" -ForegroundColor Red
    }
}

Write-Host ""

# Display installed packages
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "Step 10: Listing all installed packages" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan
pip list
Write-Host ""

# Installation summary
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "INSTALLATION SUMMARY" -ForegroundColor Cyan
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "Installation completed!" -ForegroundColor Green
Write-Host ""
Write-Host "Virtual environment location: $venvPath" -ForegroundColor Yellow
Write-Host "Python version:" -ForegroundColor Yellow
python --version
Write-Host ""
Write-Host "To activate the virtual environment in the future, run:" -ForegroundColor Yellow
Write-Host "   backend\venv\Scripts\Activate.ps1" -ForegroundColor White
Write-Host ""
Write-Host "To deactivate the virtual environment, run:" -ForegroundColor Yellow
Write-Host "   deactivate" -ForegroundColor White
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Configure your .env file in the backend directory" -ForegroundColor White
Write-Host "2. Set up PostgreSQL database" -ForegroundColor White
Write-Host "3. Run database migrations" -ForegroundColor White
Write-Host "4. Start the Flask application" -ForegroundColor White
Write-Host ""
Write-Host "============================================================================" -ForegroundColor Cyan

Read-Host "Press Enter to exit"
