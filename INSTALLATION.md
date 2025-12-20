# Installation Guide - ZMIS Backend Dependencies

## Overview

This guide provides instructions for installing all backend and machine learning dependencies for the **Zambia Mining Intelligence System (ZMIS)** on Windows.

## Prerequisites

Before running the installation scripts, ensure you have:

1. **Python 3.8 or higher** installed
   - Download from: https://www.python.org/downloads/
   - During installation, check "Add Python to PATH"

2. **pip** (Python package installer)
   - Usually comes with Python installation
   - Verify with: `pip --version`

3. **Git** (optional, for cloning repository)
   - Download from: https://git-scm.com/downloads

4. **PostgreSQL** (for database)
   - Download from: https://www.postgresql.org/download/windows/

## Installation Methods

### Method 1: Automated Installation (Windows Batch Script)

**Recommended for most users**

1. Open Command Prompt (cmd.exe) as Administrator
2. Navigate to the project root directory:
   ```cmd
   cd path\to\Jays_Project
   ```

3. Run the installation script:
   ```cmd
   install_dependencies.bat
   ```

4. Wait for the installation to complete (may take 5-15 minutes)

5. The script will:
   - Check Python installation
   - Create a virtual environment
   - Install all backend dependencies
   - Install all ML libraries (scikit-learn, XGBoost, LightGBM, etc.)
   - Verify critical packages
   - Display installation summary

### Method 2: PowerShell Script

**For advanced users or if batch script fails**

1. Open PowerShell as Administrator

2. Enable script execution (if not already enabled):
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

3. Navigate to the project root directory:
   ```powershell
   cd path\to\Jays_Project
   ```

4. Run the installation script:
   ```powershell
   .\install_dependencies.ps1
   ```

5. Follow the on-screen prompts

### Method 3: Manual Installation

**If automated scripts fail or for custom installations**

1. Open Command Prompt or PowerShell

2. Navigate to the backend directory:
   ```cmd
   cd path\to\Jays_Project\backend
   ```

3. Create a virtual environment:
   ```cmd
   python -m venv venv
   ```

4. Activate the virtual environment:
   ```cmd
   venv\Scripts\activate
   ```

5. Upgrade pip:
   ```cmd
   python -m pip install --upgrade pip
   ```

6. Install all dependencies:
   ```cmd
   pip install -r requirements-full.txt
   ```

   Or install from individual requirements files:
   ```cmd
   pip install -r requirements.txt
   pip install -r predictive_analytics\requirements.txt
   pip install -r "predictive_analytics\ZRA Tax Refund NEW\requirements.txt"
   ```

## What Gets Installed

### Web Framework
- Flask 2.3.3 (REST API framework)
- Flask-CORS (Cross-Origin Resource Sharing)
- Flask-JWT-Extended (Authentication)
- Flasgger (Swagger/OpenAPI documentation)

### Database
- psycopg2-binary (PostgreSQL adapter)

### Machine Learning - Core
- scikit-learn 1.3.0 (ML algorithms, preprocessing)
- NumPy 1.24.3 (numerical computing)
- Pandas 2.0.3 (data manipulation)

### Machine Learning - Advanced
- XGBoost (Extreme Gradient Boosting)
- LightGBM (Light Gradient Boosting)
- CatBoost (Categorical Boosting)
- imbalanced-learn (SMOTE for imbalanced datasets)
- SHAP (model explainability)

### Visualization
- matplotlib (plotting)
- seaborn (statistical visualization)
- plotly (interactive visualizations)

### Network Analysis
- networkx (fraud pattern detection)
- python-louvain (community detection)

### Testing
- pytest (testing framework)
- pytest-cov (code coverage)

### Utilities
- requests (HTTP library)
- python-dotenv (environment variables)
- pydantic (data validation)
- joblib (model serialization)
- openpyxl (Excel file handling)

## Verification

After installation, verify that critical packages are installed:

```cmd
pip show Flask
pip show scikit-learn
pip show xgboost
pip show lightgbm
pip show pandas
pip show numpy
```

Or check all installed packages:

```cmd
pip list
```

## Virtual Environment Usage

### Activating the Virtual Environment

**Command Prompt:**
```cmd
backend\venv\Scripts\activate.bat
```

**PowerShell:**
```powershell
backend\venv\Scripts\Activate.ps1
```

**Git Bash:**
```bash
source backend/venv/Scripts/activate
```

### Deactivating the Virtual Environment

```cmd
deactivate
```

## Troubleshooting

### Issue: "Python is not recognized"
**Solution**: Add Python to your system PATH
1. Search for "Environment Variables" in Windows
2. Edit "Path" under System Variables
3. Add Python installation directory (e.g., `C:\Python39\`)
4. Add Scripts directory (e.g., `C:\Python39\Scripts\`)
5. Restart Command Prompt

### Issue: "pip is not recognized"
**Solution**: Install or upgrade pip
```cmd
python -m ensurepip --upgrade
python -m pip install --upgrade pip
```

### Issue: PowerShell script execution denied
**Solution**: Enable script execution
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Issue: Package installation fails
**Solution**: Try installing with verbose output to see error details
```cmd
pip install -r requirements-full.txt --verbose
```

Or install packages individually to identify which one fails:
```cmd
pip install Flask
pip install scikit-learn
pip install xgboost
```

### Issue: "Microsoft Visual C++ 14.0 is required"
**Solution**: Install Visual C++ Build Tools
1. Download from: https://visualstudio.microsoft.com/visual-cpp-build-tools/
2. Install "Desktop development with C++"
3. Retry installation

### Issue: Virtual environment activation fails
**Solution**: Recreate the virtual environment
```cmd
rmdir /s /q venv
python -m venv venv
venv\Scripts\activate
```

## Post-Installation Steps

1. **Configure Environment Variables**
   - Copy `.env.example` to `.env` in the backend directory
   - Edit `.env` with your database credentials and configuration

2. **Set Up PostgreSQL Database**
   - Create a new database for ZMIS
   - Update database connection string in `.env`

3. **Verify ML Models**
   - Ensure all `.pkl` model files are in `backend/ml_models/`
   - Required files:
     - `gradient_boosting_revenue_mega.pkl`
     - `random_forest_fraud_mega.pkl`
     - `revenue_scaler_mega.pkl`
     - `fraud_scaler_mega.pkl`
     - `encoders_mega.pkl`

4. **Run Database Migrations** (if applicable)
   ```cmd
   python manage.py migrate
   ```

5. **Test the Installation**
   ```cmd
   python test_ml_models.py
   ```

6. **Start the Flask Application**
   ```cmd
   python app.py
   ```
   or
   ```cmd
   flask run
   ```

## System Requirements

### Minimum Requirements
- **OS**: Windows 10 or higher
- **Python**: 3.8 or higher
- **RAM**: 4 GB
- **Disk Space**: 2 GB free space
- **Processor**: Dual-core processor

### Recommended Requirements
- **OS**: Windows 10/11 (64-bit)
- **Python**: 3.9 or 3.10
- **RAM**: 8 GB or more
- **Disk Space**: 5 GB free space
- **Processor**: Quad-core processor
- **Internet**: For downloading packages and live data feeds

## Additional Resources

- **Python Documentation**: https://docs.python.org/3/
- **Flask Documentation**: https://flask.palletsprojects.com/
- **scikit-learn Documentation**: https://scikit-learn.org/stable/
- **XGBoost Documentation**: https://xgboost.readthedocs.io/
- **PostgreSQL Documentation**: https://www.postgresql.org/docs/

## Support

If you encounter issues not covered in this guide:

1. Check the error messages carefully
2. Search for the error online
3. Consult the ML_DOCUMENTATION.md for model-specific details
4. Contact the ZMIS development team

## License

This installation guide is part of the ZMIS project.

---

**Last Updated**: 2025-11-18
**Version**: 1.0
