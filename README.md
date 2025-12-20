# ZMIS - Zambia Mining Intelligence System

A unified, real-time intelligence platform for transparent and sustainable mining governance.

## 🎯 Project Overview

ZMIS addresses critical challenges in Zambia's mining sector:
- **Data Fragmentation** → Centralized PostgreSQL/PostGIS database
- **Revenue Leakage** → ML-powered fraud detection
- **Poor Forecasting** → 95% accurate revenue predictions

## 🏗️ Architecture

```
zmis/
├── backend/           # Flask API server
├── database/          # PostgreSQL setup
├── ml/               # Machine Learning models
├── docs/             # Documentation
└── tests/            # Test suites
```

## 🚀 Quick Start

### Option 1: Simple Start
```bash
python3 start.py
```

### Option 2: Docker
```bash
docker-compose up
```

### Option 3: Manual Setup
```bash
./setup.sh
cd backend
source venv/bin/activate
python app.py
```

## 📊 Core Features

- ✅ **Centralized Data Hub** - All mining data in one place
- ✅ **ML Revenue Prediction** - 95% accuracy target
- ✅ **Fraud Detection** - Automated anomaly detection
- ✅ **Role-Based Access** - Admin, Regulator, Analyst roles
- ✅ **REST API** - 15+ endpoints for data management

## 🔗 API Access

- **Server**: http://localhost:5000
- **Health Check**: http://localhost:5000/health
- **API Docs**: [docs/API.md](docs/API.md)

## 👥 Team

- **Project Lead**: Jeddidah J. Mutore
- **Backend Engineer**: [Your Name]
- **Supervisor**: Mrs. Prudence Chukwugozi

## 📋 Status

- [x] Backend API (Flask)
- [x] Database Schema (PostgreSQL/PostGIS)
- [x] Authentication (JWT)
- [x] ML Engine (Basic)
- [ ] Advanced ML Models
- [ ] Frontend Integration
- [ ] Production Deployment
