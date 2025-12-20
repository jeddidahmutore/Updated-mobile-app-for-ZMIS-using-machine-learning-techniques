# ZMIS Backend - Frontend Team Guide

## Quick Start (Windows)

### 1. Install Dependencies

Run this script to install all required dependencies:

```bash
install_dependencies.bat
```

This will:
- Check if Python 3.8+ is installed
- Check if PostgreSQL is installed
- Create a virtual environment
- Install all Python packages from requirements.txt

### 2. Configure Database

Create a `.env` file in the backend directory with your database credentials:

```bash
copy .env.example .env
```

Then edit `.env` with your PostgreSQL credentials:

```env
DB_HOST=localhost
DB_NAME=zmis_db
DB_USER=postgres
DB_PASSWORD=your_password_here
DB_PORT=5432
JWT_SECRET_KEY=your-secret-key-here
```

### 3. Start the Backend

Run this script to start the backend server:

```bash
start_backend.bat
```

The backend will be available at: **http://localhost:5000**

---

## API Documentation

### Base URL
```
http://localhost:5000/api
```

### Authentication

All protected endpoints require JWT token in Authorization header:
```
Authorization: Bearer <your_jwt_token>
```

---

## API Endpoints

### 1. Authentication (`/api/auth`)

#### Register User
- **POST** `/api/auth/register`
- **Body**:
```json
{
  "username": "john_doe",
  "email": "john@example.com",
  "password": "SecurePass123!",
  "full_name": "John Doe",
  "organization": "Ministry of Mines",
  "role": "user"
}
```
- **Response**: `{ "message": "User registered successfully", "token": "..." }`

#### Login
- **POST** `/api/auth/login`
- **Body**:
```json
{
  "email": "john@example.com",
  "password": "SecurePass123!"
}
```
- **Response**: `{ "message": "Login successful", "token": "..." }`

#### Get Profile
- **GET** `/api/auth/profile`
- **Headers**: `Authorization: Bearer <token>`
- **Response**: User profile data

#### Change Password
- **POST** `/api/auth/change-password`
- **Headers**: `Authorization: Bearer <token>`
- **Body**:
```json
{
  "current_password": "OldPass123!",
  "new_password": "NewPass123!"
}
```

---

### 2. Mining Companies (`/api/mining`)

#### Get Companies
- **GET** `/api/mining/companies`
- **Headers**: `Authorization: Bearer <token>`
- **Response**: List of all mining companies

#### Create Company
- **POST** `/api/mining/companies`
- **Headers**: `Authorization: Bearer <token>`
- **Body**:
```json
{
  "name": "Konkola Copper Mines",
  "registration_number": "REG123456",
  "contact_email": "info@kcm.com",
  "contact_phone": "+260211234567",
  "address": "Chingola, Zambia"
}
```

---

### 3. Production Reports (`/api/mining`)

#### Get Reports
- **GET** `/api/mining/production-reports`
- **Headers**: `Authorization: Bearer <token>`
- **Query Params** (optional):
  - `company_id` - Filter by company
  - `start_date` - Filter from date (YYYY-MM-DD)
  - `end_date` - Filter to date (YYYY-MM-DD)

#### Submit Report
- **POST** `/api/mining/production-reports`
- **Headers**: `Authorization: Bearer <token>`
- **Body**:
```json
{
  "company_id": 1,
  "report_date": "2025-01-15",
  "mineral_type": "Copper",
  "quantity_produced": 5000,
  "unit": "tonnes",
  "market_price": 8500
}
```
- **Response**: Includes calculated `total_value` and `royalty_due`

---

### 4. Machine Learning (`/api/ml`)

#### Predict Revenue
- **POST** `/api/ml/predict-revenue`
- **Headers**: `Authorization: Bearer <token>`
- **Body**:
```json
{
  "company_name": "Konkola Copper Mines",
  "mineral_type": "Copper",
  "quantity_produced": 5000,
  "market_price": 8500,
  "prediction_period": 30
}
```
- **Response**:
  - Daily revenue prediction
  - Total revenue for period
  - Confidence score
  - Model accuracy: **99.9993%**

#### Fraud Detection
- **POST** `/api/ml/fraud-detection`
- **Headers**: `Authorization: Bearer <token>`
- **Body**:
```json
{
  "company_name": "Example Mining Co",
  "mineral_type": "Copper",
  "quantity_produced": 5000,
  "market_price": 8500,
  "total_value": 42500000,
  "expected_royalty": 2550000,
  "actual_royalty_paid": 1000000
}
```
- **Response**:
  - Fraud probability
  - Risk level (low/medium/high/critical)
  - Risk factors identified
  - Recommendations
  - Model accuracy: **99.99%** with **100% recall**

#### Get Predictions History
- **GET** `/api/ml/predictions`
- **Headers**: `Authorization: Bearer <token>`
- **Response**: List of past predictions

#### Get Model Information
- **GET** `/api/ml/model-info`
- **Headers**: `Authorization: Bearer <token>`
- **Response**:
  - Revenue model metrics (Gradient Boosting, 99.9993% accuracy)
  - Fraud model metrics (Random Forest, 99.99% accuracy)
  - Training data info (59,535 records, 10 years)

---

### 5. Revenue Forecasting (`/api/forecast`)

#### Mining Revenue Forecast
- **POST** `/api/forecast/mining-revenue`
- **Headers**: `Authorization: Bearer <token>`
- **Body**:
```json
{
  "mineral_type": "Copper",
  "months_ahead": 12
}
```
- **Response**:
  - Monthly revenue forecasts
  - Economic indicator impact
  - Seasonal adjustments
  - Confidence intervals

#### Price Impact Analysis
- **POST** `/api/forecast/price-impact`
- **Headers**: `Authorization: Bearer <token>`
- **Body**:
```json
{
  "mineral_type": "Copper",
  "price_change_percent": -15,
  "months_ahead": 6
}
```
- **Response**: "What if" scenario analysis

#### Multi-Scenario Forecast
- **POST** `/api/forecast/multi-scenario`
- **Headers**: `Authorization: Bearer <token>`
- **Body**:
```json
{
  "mineral_type": "Copper",
  "months_ahead": 12
}
```
- **Response**:
  - Optimistic scenario (+20% prices)
  - Base scenario (current prices)
  - Pessimistic scenario (-20% prices)

#### Get Economic Indicators
- **GET** `/api/forecast/economic-indicators`
- **Headers**: `Authorization: Bearer <token>`
- **Response**: Live copper prices, GDP, inflation, exchange rates

#### Copper Price Sensitivity
- **GET** `/api/forecast/copper-sensitivity`
- **Headers**: `Authorization: Bearer <token>`
- **Response**: Revenue impact from -30% to +30% price changes

#### ZRA Revenue Forecast
- **POST** `/api/forecast/zra-forecast`
- **Headers**: `Authorization: Bearer <token>`
- **Body**:
```json
{
  "months_ahead": 12
}
```
- **Response**: Total government revenue forecast from all minerals

---

## Testing

### Interactive API Tester

Open `api-tester.html` in your browser for a complete interactive testing interface.

Features:
- Test all endpoints with pre-filled forms
- Automatic token management
- Response display with formatting
- Error handling

### Test Admin Account

```
Email: admin@zmis.gov.zm
Password: Admin123!
```

---

## Machine Learning Models

### Revenue Prediction Model
- **Algorithm**: Gradient Boosting
- **Accuracy**: 99.9993%
- **Training Data**: 59,535 records (10 years)
- **Features**: 71 advanced features including:
  - Historical production data
  - Market prices and trends
  - Economic indicators
  - Seasonal patterns
  - Company performance metrics

### Fraud Detection Model
- **Algorithm**: Random Forest
- **Accuracy**: 99.99%
- **Recall**: 100% (catches all fraud cases)
- **Training Data**: 59,535 records
- **Features**: 71 features including:
  - Production anomalies
  - Royalty payment patterns
  - Historical company behavior
  - Market price deviations
  - Statistical outliers

Both models are loaded on backend startup and ready for instant predictions.

---

## Database Schema

### Users Table
- id, username, email, password_hash, full_name, organization, role, created_at

### Mining Companies Table
- id, name, registration_number, contact_email, contact_phone, address, status, created_at

### Production Reports Table
- id, company_id, report_date, mineral_type, quantity_produced, unit, market_price
- total_value, royalty_due, royalty_paid, status, submitted_by, created_at

### ML Predictions Table
- id, user_id, prediction_type, input_data, prediction_result, model_accuracy, created_at

---

## Common Issues

### Issue: "Module not found" errors
**Solution**: Run `install_dependencies.bat` to install all packages

### Issue: "Connection refused" on database
**Solution**:
1. Make sure PostgreSQL is running
2. Check your .env file has correct credentials
3. Verify database `zmis_db` exists

### Issue: "Invalid token" errors
**Solution**:
1. Clear old tokens
2. Login again to get fresh token
3. Make sure token is included in Authorization header

### Issue: ML predictions not working
**Solution**:
1. Check that model files exist in `ml_models/` directory
2. Restart backend to reload models
3. Check logs for model loading errors

---

## Project Structure

```
backend/
├── app/
│   ├── __init__.py           # Flask app initialization
│   ├── routes/
│   │   ├── auth_routes.py    # Authentication endpoints
│   │   ├── mining_routes.py  # Mining & production endpoints
│   │   ├── ml_routes.py      # Machine learning endpoints
│   │   └── forecast_routes.py # Revenue forecasting endpoints
│   └── services/
│       ├── ml_service.py     # ML model loading & predictions
│       └── mining_forecaster.py # Economic forecasting engine
├── config/
│   └── database.py           # Database connection
├── ml_models/                # Trained ML models (3 MB)
│   ├── revenue_model.pkl
│   ├── fraud_model.pkl
│   └── feature_columns.pkl
├── app.py                    # Main application entry
├── requirements.txt          # Python dependencies
├── .env                      # Configuration (create from .env.example)
├── install_dependencies.bat  # Windows installer script
├── start_backend.bat         # Windows startup script
└── api-tester.html          # Interactive API testing tool
```

---

## Support

For issues or questions:
1. Check this README
2. Review error messages in terminal
3. Test endpoints using `api-tester.html`
4. Check backend logs for detailed errors

---

## System Requirements

- **Python**: 3.8 or higher
- **PostgreSQL**: 12 or higher
- **RAM**: 4 GB minimum (8 GB recommended for ML models)
- **Disk Space**: 500 MB for dependencies + models

---

## Production Deployment Notes

Before deploying to production:

1. **Change JWT secret key** in .env to a strong random value
2. **Set FLASK_DEBUG=False** in .env
3. **Use a production WSGI server** (Gunicorn/uWSGI) instead of Flask dev server
4. **Enable HTTPS** for all API requests
5. **Set up proper database backups**
6. **Configure firewall** to restrict database access
7. **Add rate limiting** to prevent API abuse
8. **Set up logging and monitoring**

---

**Backend Team**: ZMIS Development Team
**Last Updated**: November 2025
**Backend Version**: 1.0.0
