# Frontend Integration Guide - ZMIS Backend API

This guide provides everything the frontend team needs to integrate with the ZMIS (Zambia Mining Intelligence System) backend API.

## Table of Contents
- [Quick Start](#quick-start)
- [Base URL & Environment](#base-url--environment)
- [Authentication](#authentication)
- [API Response Format](#api-response-format)
- [Error Handling](#error-handling)
- [Pagination](#pagination)
- [API Endpoints](#api-endpoints)
- [TypeScript Types](#typescript-types)
- [Example Code](#example-code)
- [Best Practices](#best-practices)

---

## Quick Start

### 1. Access API Documentation
Interactive API documentation is available at:
```
http://localhost:5000/api-docs
```

### 2. Health Check
Verify the API is running:
```bash
curl http://localhost:5000/health
```

Response:
```json
{
  "status": "healthy",
  "timestamp": "2025-01-15T10:30:00Z",
  "version": "1.0.0",
  "service": "ZMIS Backend",
  "database": "connected",
  "environment": "development"
}
```

---

## Base URL & Environment

### Development
```
BASE_URL = "http://localhost:5000"
```

### Production
```
BASE_URL = "https://api.zmis.gov.zm"
```

**Environment Variable Setup:**
```javascript
// .env or .env.local
VITE_API_BASE_URL=http://localhost:5000
VITE_API_TIMEOUT=30000
```

---

## Authentication

### JWT Token-Based Authentication

All protected endpoints require a JWT token in the Authorization header.

#### 1. Register a New User
```http
POST /api/auth/register
Content-Type: application/json

{
  "username": "john_analyst",
  "email": "john@mining.gov.zm",
  "password": "SecurePass123",
  "role": "analyst"
}
```

**Password Requirements:**
- Minimum 8 characters
- At least one uppercase letter
- At least one lowercase letter
- At least one digit

**Available Roles:**
- `admin` - Full system access
- `regulator` - Government regulatory access
- `analyst` - Data analysis access
- `inspector` - Field inspection access

**Success Response (201):**
```json
{
  "success": true,
  "message": "User registered successfully",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "token_type": "Bearer",
    "expires_in": 86400,
    "user": {
      "id": 1,
      "username": "john_analyst",
      "email": "john@mining.gov.zm",
      "role": "analyst",
      "is_active": true,
      "created_at": "2025-01-15T10:00:00Z"
    }
  },
  "timestamp": "2025-01-15T10:00:00Z"
}
```

#### 2. Login
```http
POST /api/auth/login
Content-Type: application/json

{
  "username_or_email": "john_analyst",
  "password": "SecurePass123"
}
```

**Success Response (200):**
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "token_type": "Bearer",
    "expires_in": 86400,
    "user": {
      "id": 1,
      "username": "john_analyst",
      "email": "john@mining.gov.zm",
      "role": "analyst",
      "is_active": true,
      "created_at": "2025-01-15T10:00:00Z"
    }
  },
  "timestamp": "2025-01-15T10:00:00Z"
}
```

#### 3. Using the Token
Include the token in all subsequent requests:
```http
GET /api/auth/profile
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

#### 4. Token Expiration
Tokens expire after 24 hours by default. Handle token expiration:
```javascript
// Check for token expiration error
if (error.error_code === 'EXPIRED_TOKEN') {
  // Redirect to login or refresh token
  redirectToLogin();
}
```

---

## API Response Format

All API responses follow a standardized format for consistency.

### Success Response
```typescript
interface ApiResponse<T> {
  success: true;
  message: string;
  data: T;
  timestamp: string; // ISO 8601 format
}
```

**Example:**
```json
{
  "success": true,
  "message": "Company created successfully",
  "data": {
    "id": 1,
    "name": "Konkola Copper Mines",
    "registration_number": "REG-2024-001"
  },
  "timestamp": "2025-01-15T10:30:00Z"
}
```

### Error Response
```typescript
interface ErrorResponse {
  success: false;
  message: string;
  error_code: string;
  details: Array<{
    field?: string;
    message: string;
    code?: string;
  }> | null;
  timestamp: string;
}
```

**Example:**
```json
{
  "success": false,
  "message": "Validation error",
  "error_code": "VALIDATION_ERROR",
  "details": [
    {
      "field": "email",
      "message": "Invalid email format",
      "code": "INVALID_FORMAT"
    }
  ],
  "timestamp": "2025-01-15T10:30:00Z"
}
```

### Paginated Response
```typescript
interface PaginatedResponse<T> {
  success: true;
  message: string;
  data: T[];
  pagination: {
    page: number;
    per_page: number;
    total_items: number;
    total_pages: number;
    has_next: boolean;
    has_prev: boolean;
  };
  timestamp: string;
}
```

**Example:**
```json
{
  "success": true,
  "message": "Production reports retrieved successfully",
  "data": [
    {
      "id": 1,
      "company_id": 1,
      "mineral_type": "copper",
      "quantity_produced": 5000.0
    }
  ],
  "pagination": {
    "page": 1,
    "per_page": 20,
    "total_items": 156,
    "total_pages": 8,
    "has_next": true,
    "has_prev": false
  },
  "timestamp": "2025-01-15T10:30:00Z"
}
```

---

## Error Handling

### HTTP Status Codes

| Code | Description | Meaning |
|------|-------------|---------|
| 200 | OK | Request successful |
| 201 | Created | Resource created successfully |
| 400 | Bad Request | Invalid input/validation error |
| 401 | Unauthorized | Missing or invalid token |
| 403 | Forbidden | Insufficient permissions |
| 404 | Not Found | Resource not found |
| 409 | Conflict | Resource already exists |
| 422 | Unprocessable Entity | Insufficient data |
| 500 | Internal Server Error | Server error |

### Error Codes

| Error Code | HTTP Status | Description |
|------------|-------------|-------------|
| `VALIDATION_ERROR` | 400 | Input validation failed |
| `AUTHENTICATION_ERROR` | 401 | Invalid credentials |
| `MISSING_TOKEN` | 401 | No auth token provided |
| `INVALID_TOKEN` | 401 | Token is invalid |
| `EXPIRED_TOKEN` | 401 | Token has expired |
| `AUTHORIZATION_ERROR` | 403 | Insufficient permissions |
| `NOT_FOUND_ERROR` | 404 | Resource not found |
| `CONFLICT_ERROR` | 409 | Duplicate resource |
| `INSUFFICIENT_DATA_ERROR` | 422 | Not enough data |
| `DATABASE_ERROR` | 500 | Database operation failed |
| `ML_MODEL_ERROR` | 500 | ML operation failed |

### Request Tracking
Every response includes an `X-Request-ID` header for debugging:
```http
X-Request-ID: 550e8400-e29b-41d4-a716-446655440000
```

---

## Pagination

### Query Parameters
```http
GET /api/mining/production-reports?page=2&per_page=50
```

**Parameters:**
- `page` (integer, default: 1) - Page number (min: 1)
- `per_page` (integer, default: 20) - Items per page (min: 1, max: 100)

### Pagination Metadata
```json
{
  "pagination": {
    "page": 2,
    "per_page": 50,
    "total_items": 250,
    "total_pages": 5,
    "has_next": true,
    "has_prev": true
  }
}
```

### Filtering & Sorting
```http
GET /api/mining/production-reports?company_id=1&start_date=2025-01-01&end_date=2025-01-31&sort_by=report_date&order=desc
```

**Common Filter Parameters:**
- `company_id` - Filter by company
- `start_date` / `end_date` - Date range (YYYY-MM-DD)
- `mineral_type` - Filter by mineral
- `status` - Filter by status
- `sort_by` - Field to sort by
- `order` - Sort direction (`asc` or `desc`)

---

## API Endpoints

### Authentication

#### POST /api/auth/register
Register a new user.

**Request:**
```json
{
  "username": "john_analyst",
  "email": "john@mining.gov.zm",
  "password": "SecurePass123",
  "role": "analyst"
}
```

#### POST /api/auth/login
Authenticate and get JWT token.

**Request:**
```json
{
  "username_or_email": "john_analyst",
  "password": "SecurePass123"
}
```

#### GET /api/auth/profile
Get current user profile (requires auth).

**Headers:**
```
Authorization: Bearer <token>
```

#### POST /api/auth/change-password
Change user password (requires auth).

**Request:**
```json
{
  "current_password": "OldPass123",
  "new_password": "NewSecurePass456"
}
```

---

### Mining Companies

#### GET /api/mining/companies
List all mining companies (supports pagination).

**Query Parameters:**
- `page` - Page number
- `per_page` - Items per page
- `status` - Filter by status (active/inactive)

#### POST /api/mining/companies
Create a new mining company (admin/regulator only).

**Request:**
```json
{
  "name": "Konkola Copper Mines",
  "registration_number": "REG-2024-001",
  "contact_email": "info@kcm.com.zm",
  "contact_phone": "+260211234567",
  "address": "Chingola, Copperbelt Province, Zambia",
  "status": "active"
}
```

---

### Production Reports

#### GET /api/mining/production-reports
Get production reports with filtering and pagination.

**Query Parameters:**
- `company_id` - Filter by company
- `start_date` - Start date (YYYY-MM-DD)
- `end_date` - End date (YYYY-MM-DD)
- `mineral_type` - Filter by mineral
- `status` - Filter by status
- `page` - Page number
- `per_page` - Items per page

#### POST /api/mining/production-reports
Submit a new production report (requires auth).

**Request:**
```json
{
  "company_id": 1,
  "license_id": 1,
  "report_date": "2025-01-15",
  "mineral_type": "copper",
  "quantity_produced": 5000.0,
  "unit": "tonnes",
  "market_price": 8500.00
}
```

**Note:** `total_value` and `royalty_due` are auto-calculated (6% royalty rate).

---

### Machine Learning

#### POST /api/ml/predict-revenue
Predict revenue for a mineral type.

**Request:**
```json
{
  "mineral_type": "copper",
  "prediction_period": 30
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "mineral_type": "copper",
    "prediction_period_days": 30,
    "predicted_revenue": 45000000.00,
    "confidence_score": 0.87,
    "trend_analysis": {
      "direction": "increasing",
      "strength": "moderate",
      "volatility": "low"
    },
    "historical_avg_revenue": 42000000.00,
    "prediction_date": "2025-01-15T10:30:00Z",
    "model_version": "v1.0"
  }
}
```

#### POST /api/ml/fraud-detection
Detect anomalies in production reports.

**Request:**
```json
{
  "report_id": 123
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "report_id": 123,
    "is_anomalous": true,
    "risk_level": "High",
    "risk_score": 85.5,
    "anomalies_detected": [
      {
        "field": "quantity_produced",
        "expected_range": "4000-6000 tonnes",
        "actual_value": 15000.0,
        "deviation_percentage": 150.0
      }
    ],
    "recommendation": "Manual review required",
    "analyzed_at": "2025-01-15T10:30:00Z"
  }
}
```

#### GET /api/ml/predictions
Get historical predictions (supports pagination).

#### GET /api/ml/model-performance
Get ML model performance metrics.

---

## TypeScript Types

```typescript
// ============= Common Types =============

interface ApiResponse<T> {
  success: true;
  message: string;
  data: T;
  timestamp: string;
}

interface ErrorResponse {
  success: false;
  message: string;
  error_code: string;
  details: ErrorDetail[] | null;
  timestamp: string;
}

interface ErrorDetail {
  field?: string;
  message: string;
  code?: string;
}

interface PaginationMeta {
  page: number;
  per_page: number;
  total_items: number;
  total_pages: number;
  has_next: boolean;
  has_prev: boolean;
}

interface PaginatedResponse<T> {
  success: true;
  message: string;
  data: T[];
  pagination: PaginationMeta;
  timestamp: string;
}

// ============= User Types =============

type UserRole = 'admin' | 'regulator' | 'analyst' | 'inspector';

interface User {
  id: number;
  username: string;
  email: string;
  role: UserRole;
  is_active: boolean;
  created_at: string;
}

interface RegisterRequest {
  username: string;
  email: string;
  password: string;
  role: UserRole;
}

interface LoginRequest {
  username_or_email: string;
  password: string;
}

interface AuthResponse {
  access_token: string;
  token_type: 'Bearer';
  expires_in: number;
  user: User;
}

interface ChangePasswordRequest {
  current_password: string;
  new_password: string;
}

// ============= Company Types =============

type CompanyStatus = 'active' | 'inactive';

interface Company {
  id: number;
  name: string;
  registration_number: string;
  contact_email: string;
  contact_phone: string;
  address: string;
  status: CompanyStatus;
  created_at: string;
}

interface CreateCompanyRequest {
  name: string;
  registration_number: string;
  contact_email: string;
  contact_phone: string;
  address: string;
  status?: CompanyStatus;
}

// ============= Production Report Types =============

type MineralType = 'copper' | 'cobalt' | 'gold' | 'emerald' | 'manganese' | 'zinc';
type MeasurementUnit = 'tonnes' | 'kg' | 'grams' | 'carats' | 'ounces';
type ReportStatus = 'pending' | 'approved' | 'rejected';

interface ProductionReport {
  id: number;
  company_id: number;
  license_id: number;
  report_date: string;
  mineral_type: MineralType;
  quantity_produced: number;
  unit: MeasurementUnit;
  market_price: number;
  total_value: number;
  royalty_due: number;
  royalty_paid: number | null;
  status: ReportStatus;
  submitted_by: number;
  created_at: string;
}

interface CreateProductionReportRequest {
  company_id: number;
  license_id: number;
  report_date: string; // YYYY-MM-DD
  mineral_type: MineralType;
  quantity_produced: number;
  unit: MeasurementUnit;
  market_price: number;
}

interface ProductionReportFilters {
  company_id?: number;
  start_date?: string;
  end_date?: string;
  mineral_type?: MineralType;
  status?: ReportStatus;
  page?: number;
  per_page?: number;
}

// ============= ML Types =============

interface RevenuePredictionRequest {
  mineral_type: MineralType;
  prediction_period?: number; // days
}

interface TrendAnalysis {
  direction: 'increasing' | 'decreasing' | 'stable';
  strength: 'strong' | 'moderate' | 'weak';
  volatility: 'high' | 'medium' | 'low';
}

interface RevenuePrediction {
  mineral_type: MineralType;
  prediction_period_days: number;
  predicted_revenue: number;
  confidence_score: number;
  trend_analysis: TrendAnalysis;
  historical_avg_revenue: number;
  prediction_date: string;
  model_version: string;
}

interface FraudDetectionRequest {
  report_id: number;
}

interface AnomalyDetail {
  field: string;
  expected_range: string;
  actual_value: number;
  deviation_percentage: number;
}

interface FraudDetectionResult {
  report_id: number;
  is_anomalous: boolean;
  risk_level: 'Low' | 'Medium' | 'High';
  risk_score: number;
  anomalies_detected: AnomalyDetail[];
  recommendation: string;
  analyzed_at: string;
}

// ============= Health Check =============

interface HealthCheck {
  status: 'healthy' | 'unhealthy';
  timestamp: string;
  version: string;
  service: string;
  database: string;
  environment: string;
}
```

---

## Example Code

### React + TypeScript Example with Axios

```typescript
// src/services/api.ts
import axios, { AxiosInstance, AxiosError } from 'axios';

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:5000';

// Create axios instance
const apiClient: AxiosInstance = axios.create({
  baseURL: API_BASE_URL,
  timeout: 30000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request interceptor - Add auth token
apiClient.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('access_token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => Promise.reject(error)
);

// Response interceptor - Handle errors
apiClient.interceptors.response.use(
  (response) => response.data,
  (error: AxiosError<ErrorResponse>) => {
    if (error.response) {
      const errorData = error.response.data;

      // Handle token expiration
      if (errorData.error_code === 'EXPIRED_TOKEN') {
        localStorage.removeItem('access_token');
        window.location.href = '/login';
      }

      return Promise.reject(errorData);
    }

    return Promise.reject({
      success: false,
      message: 'Network error',
      error_code: 'NETWORK_ERROR',
      details: null,
      timestamp: new Date().toISOString(),
    });
  }
);

export default apiClient;
```

```typescript
// src/services/authService.ts
import apiClient from './api';
import type { ApiResponse, AuthResponse, LoginRequest, RegisterRequest, User } from '../types';

export const authService = {
  async register(data: RegisterRequest): Promise<ApiResponse<AuthResponse>> {
    const response = await apiClient.post<any, ApiResponse<AuthResponse>>('/api/auth/register', data);
    // Store token
    localStorage.setItem('access_token', response.data.access_token);
    return response;
  },

  async login(data: LoginRequest): Promise<ApiResponse<AuthResponse>> {
    const response = await apiClient.post<any, ApiResponse<AuthResponse>>('/api/auth/login', data);
    // Store token
    localStorage.setItem('access_token', response.data.access_token);
    return response;
  },

  async getProfile(): Promise<ApiResponse<User>> {
    return apiClient.get<any, ApiResponse<User>>('/api/auth/profile');
  },

  logout() {
    localStorage.removeItem('access_token');
    window.location.href = '/login';
  },
};
```

```typescript
// src/services/miningService.ts
import apiClient from './api';
import type {
  ApiResponse,
  PaginatedResponse,
  Company,
  CreateCompanyRequest,
  ProductionReport,
  CreateProductionReportRequest,
  ProductionReportFilters
} from '../types';

export const miningService = {
  async getCompanies(page = 1, perPage = 20): Promise<PaginatedResponse<Company>> {
    return apiClient.get<any, PaginatedResponse<Company>>('/api/mining/companies', {
      params: { page, per_page: perPage }
    });
  },

  async createCompany(data: CreateCompanyRequest): Promise<ApiResponse<Company>> {
    return apiClient.post<any, ApiResponse<Company>>('/api/mining/companies', data);
  },

  async getProductionReports(filters: ProductionReportFilters): Promise<PaginatedResponse<ProductionReport>> {
    return apiClient.get<any, PaginatedResponse<ProductionReport>>('/api/mining/production-reports', {
      params: filters
    });
  },

  async createProductionReport(data: CreateProductionReportRequest): Promise<ApiResponse<ProductionReport>> {
    return apiClient.post<any, ApiResponse<ProductionReport>>('/api/mining/production-reports', data);
  },
};
```

```typescript
// src/hooks/useAuth.ts
import { useState, useEffect } from 'react';
import { authService } from '../services/authService';
import type { User } from '../types';

export const useAuth = () => {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const loadUser = async () => {
      try {
        const response = await authService.getProfile();
        setUser(response.data);
      } catch (error) {
        console.error('Failed to load user:', error);
      } finally {
        setLoading(false);
      }
    };

    if (localStorage.getItem('access_token')) {
      loadUser();
    } else {
      setLoading(false);
    }
  }, []);

  return { user, loading };
};
```

```tsx
// src/components/ProductionReportsList.tsx
import React, { useState, useEffect } from 'react';
import { miningService } from '../services/miningService';
import type { ProductionReport, ErrorResponse } from '../types';

export const ProductionReportsList: React.FC = () => {
  const [reports, setReports] = useState<ProductionReport[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(0);

  useEffect(() => {
    const loadReports = async () => {
      try {
        setLoading(true);
        const response = await miningService.getProductionReports({ page, per_page: 20 });
        setReports(response.data);
        setTotalPages(response.pagination.total_pages);
        setError(null);
      } catch (err) {
        const errorData = err as ErrorResponse;
        setError(errorData.message);
      } finally {
        setLoading(false);
      }
    };

    loadReports();
  }, [page]);

  if (loading) return <div>Loading...</div>;
  if (error) return <div>Error: {error}</div>;

  return (
    <div>
      <h2>Production Reports</h2>
      <table>
        <thead>
          <tr>
            <th>Date</th>
            <th>Mineral</th>
            <th>Quantity</th>
            <th>Status</th>
          </tr>
        </thead>
        <tbody>
          {reports.map((report) => (
            <tr key={report.id}>
              <td>{report.report_date}</td>
              <td>{report.mineral_type}</td>
              <td>{report.quantity_produced} {report.unit}</td>
              <td>{report.status}</td>
            </tr>
          ))}
        </tbody>
      </table>

      <div>
        <button onClick={() => setPage(p => p - 1)} disabled={page === 1}>
          Previous
        </button>
        <span>Page {page} of {totalPages}</span>
        <button onClick={() => setPage(p => p + 1)} disabled={page === totalPages}>
          Next
        </button>
      </div>
    </div>
  );
};
```

---

## Best Practices

### 1. Token Management
- Store tokens in `localStorage` or `sessionStorage`
- Clear tokens on logout
- Handle token expiration gracefully
- Never expose tokens in console logs

### 2. Error Handling
- Always check `success` field in responses
- Display user-friendly error messages
- Log detailed errors for debugging
- Handle network errors separately

### 3. Loading States
- Show loading indicators during API calls
- Disable submit buttons during requests
- Implement optimistic UI updates where appropriate

### 4. Request Optimization
- Implement request debouncing for search
- Cache responses when appropriate
- Use pagination for large datasets
- Cancel pending requests on unmount

### 5. Security
- Always use HTTPS in production
- Validate user input before sending
- Never store sensitive data in localStorage
- Implement CSRF protection if using cookies

### 6. Performance
- Implement lazy loading for images
- Use React Query or SWR for caching
- Minimize unnecessary re-renders
- Implement virtual scrolling for large lists

---

## Support

For issues or questions:
- **Email**: support@zmis.gov.zm
- **API Docs**: http://localhost:5000/api-docs
- **GitHub Issues**: [Create an issue]

---

## Changelog

### v1.0.0 (2025-01-15)
- Initial release
- JWT authentication
- Mining company management
- Production reporting
- ML predictions
- Fraud detection
- Comprehensive API documentation
