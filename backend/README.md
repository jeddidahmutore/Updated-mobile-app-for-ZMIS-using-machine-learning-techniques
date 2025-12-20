# ZMIS Backend API

Flask-based REST API for the Zambia Mining Intelligence System.

## 🚀 Quick Start

```bash
# Install dependencies
pip install -r requirements.txt

# Set up environment
cp .env.example .env

# Run server
python app.py
```

## 📋 API Endpoints

### Authentication
- `POST /api/auth/register` - Register user
- `POST /api/auth/login` - User login
- `GET /api/auth/profile` - Get profile

### Mining Data
- `GET /api/mining/companies` - List companies
- `POST /api/mining/companies` - Create company
- `GET /api/mining/production-reports` - Get reports
- `POST /api/mining/production-reports` - Submit report

### Machine Learning
- `POST /api/ml/predict-revenue` - Predict revenue
- `POST /api/ml/fraud-detection` - Detect fraud
- `GET /api/ml/predictions` - Get predictions

## 🔧 Configuration

Required environment variables:
```env
DB_HOST=localhost
DB_NAME=zmis_db
DB_USER=zmis_user
DB_PASSWORD=zmis_password
JWT_SECRET_KEY=your-secret-key
```

## 🗄️ Database

PostgreSQL with PostGIS extension required.

Run setup:
```bash
psql -f ../database/setup.sql
```

## 🧪 Testing

```bash
python -m pytest tests/
```
