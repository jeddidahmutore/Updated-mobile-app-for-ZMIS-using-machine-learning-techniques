# ZMIS API Documentation

## Base URL
```
http://localhost:5000/api
```

## Authentication
All protected endpoints require a JWT token in the Authorization header:
```
Authorization: Bearer <token>
```

## Endpoints

### Authentication (`/auth`)

#### POST /auth/register
Register a new user
```json
{
  "username": "inspector1",
  "email": "inspector@zmis.gov.zm",
  "password": "password123",
  "role": "inspector"
}
```

#### POST /auth/login
User login
```json
{
  "username": "inspector1",
  "password": "password123"
}
```

#### GET /auth/profile
Get user profile (requires authentication)

### Mining Data (`/mining`)

#### GET /mining/companies
Get all mining companies

#### POST /mining/companies
Create a new mining company (admin/regulator only)
```json
{
  "name": "Copper Mining Ltd",
  "registration_number": "CM001",
  "contact_email": "info@copperming.com",
  "contact_phone": "+260123456789",
  "address": "Kitwe, Zambia"
}
```

#### GET /mining/production-reports
Get production reports
Query parameters:
- `company_id`: Filter by company
- `start_date`: Start date (YYYY-MM-DD)
- `end_date`: End date (YYYY-MM-DD)

#### POST /mining/production-reports
Submit a production report
```json
{
  "company_id": 1,
  "report_date": "2025-11-12",
  "mineral_type": "copper",
  "quantity_produced": 1000.5,
  "unit": "tonnes",
  "market_price": 8500.00
}
```

### Machine Learning (`/ml`)

#### POST /ml/predict-revenue
Predict mining revenue (admin/regulator/analyst only)
```json
{
  "mineral_type": "copper",
  "prediction_period": 30
}
```

#### POST /ml/fraud-detection
Detect potential fraud in reports (admin/regulator/analyst only)
```json
{
  "report_id": 123
}
```

#### GET /ml/predictions
Get historical predictions

### Mobile (`/mobile`)

#### POST /mobile/sync
Sync offline data from mobile app (inspector/admin only)
```json
{
  "inspections": [
    {
      "company_id": 1,
      "inspection_date": "2025-11-12",
      "inspection_type": "routine",
      "latitude": -15.4167,
      "longitude": 28.2833,
      "findings": "All equipment operational",
      "compliance_status": "compliant",
      "photos": ["photo1.jpg", "photo2.jpg"]
    }
  ]
}
```

#### GET /mobile/inspections
Get inspections for mobile app

#### GET /mobile/companies/nearby
Get companies near inspector's location
Query parameters:
- `latitude`: Inspector's latitude
- `longitude`: Inspector's longitude
- `radius`: Search radius in km (default: 50)

#### GET /mobile/offline-data
Get data for offline use in mobile app

## Response Format

### Success Response
```json
{
  "message": "Operation successful",
  "data": { ... }
}
```

### Error Response
```json
{
  "error": "Error description"
}
```

## Status Codes
- 200: Success
- 201: Created
- 400: Bad Request
- 401: Unauthorized
- 403: Forbidden
- 404: Not Found
- 500: Internal Server Error
