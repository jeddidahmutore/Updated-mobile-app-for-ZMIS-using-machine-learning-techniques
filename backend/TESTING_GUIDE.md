# API Testing Guide

This guide explains how to test all ZMIS API endpoints using either the interactive HTML tester or Postman.

---

## Option 1: HTML API Tester (Recommended for Quick Testing)

### Setup

1. **Start the Backend Server**
   ```bash
   cd backend
   python app.py
   ```

2. **Open the HTML Tester**
   - Simply open `api-tester.html` in your web browser
   - Or navigate to: `file:///path/to/backend/api-tester.html`

### Features

- ✅ **Interactive UI** - Beautiful, easy-to-use interface
- ✅ **Auto Token Management** - Automatically saves and uses JWT tokens
- ✅ **Pre-filled Examples** - All requests come with example data
- ✅ **Real-time Response** - See responses instantly with syntax highlighting
- ✅ **No Installation** - Works directly in your browser

### How to Use

1. **Configure Base URL** (if not using default)
   - The default is `http://localhost:5000`
   - Change it in the settings panel if needed

2. **Test Authentication Flow**
   ```
   a. Click "Register User" → Send Request
   b. Token is automatically saved
   c. Click "Get Profile" → Uses saved token automatically
   ```

3. **Test Other Endpoints**
   - Click any endpoint in the sidebar
   - Modify the JSON body if needed
   - Click "Send Request"
   - View the response below

4. **Testing with Filters**
   - For "List Companies" and "List Reports", you can:
     - Change page number
     - Change items per page
     - Add filters (company ID, date range, etc.)

### Quick Test Workflow

```bash
1. Register → Token saved automatically
2. Get Profile → Verify auth works
3. Create Company → Test protected endpoint
4. List Companies → See pagination
5. Create Report → Submit production data
6. Predict Revenue → Test ML endpoint
7. Fraud Detection → Test anomaly detection
```

---

## Option 2: Postman Collection

### Import the Collection

1. **Open Postman**

2. **Import Collection**
   - Click "Import" button
   - Select `ZMIS_API.postman_collection.json`
   - Collection will appear in your workspace

3. **Set Variables**
   - Collection has two variables:
     - `base_url` - Default: `http://localhost:5000`
     - `access_token` - Auto-populated after login

### Features

- ✅ **Organized Folders** - Endpoints grouped by category
- ✅ **Auto Token Capture** - Login/Register automatically save tokens
- ✅ **Query Parameters** - Easy filter configuration
- ✅ **Request Examples** - All requests include sample data
- ✅ **Team Sharing** - Share collection with your team

### How to Use

1. **Start with Authentication**
   ```
   Authentication → Register User
   OR
   Authentication → Login
   ```
   - Token automatically saved to `{{access_token}}`

2. **Test Protected Endpoints**
   - All endpoints that require auth will use `{{access_token}}` automatically
   - No need to manually add Authorization header

3. **Customize Requests**
   - Edit JSON bodies
   - Enable/disable query parameters
   - Change collection variables

### Postman Environment Setup (Optional)

Create separate environments for dev/prod:

**Development Environment:**
```json
{
  "base_url": "http://localhost:5000",
  "access_token": ""
}
```

**Production Environment:**
```json
{
  "base_url": "https://api.zmis.gov.zm",
  "access_token": ""
}
```

---

## Complete Testing Checklist

### 1. Authentication Endpoints

- [ ] **Register User**
  ```
  POST /api/auth/register
  Expected: 201 Created with token
  ```

- [ ] **Login**
  ```
  POST /api/auth/login
  Expected: 200 OK with token
  ```

- [ ] **Get Profile**
  ```
  GET /api/auth/profile
  Expected: 200 OK with user data
  ```

- [ ] **Change Password**
  ```
  POST /api/auth/change-password
  Expected: 200 OK
  ```

### 2. Company Endpoints

- [ ] **List Companies (No Auth)**
  ```
  GET /api/mining/companies?page=1&per_page=20
  Expected: 200 OK with pagination
  ```

- [ ] **Create Company (Requires Auth)**
  ```
  POST /api/mining/companies
  Expected: 201 Created OR 403 if not admin/regulator
  ```

### 3. Production Report Endpoints

- [ ] **List Reports**
  ```
  GET /api/mining/production-reports
  Expected: 200 OK with pagination
  ```

- [ ] **List Reports with Filters**
  ```
  GET /api/mining/production-reports?company_id=1&start_date=2025-01-01
  Expected: 200 OK with filtered results
  ```

- [ ] **Create Report (Requires Auth)**
  ```
  POST /api/mining/production-reports
  Expected: 201 Created with auto-calculated totals
  ```

### 4. ML Endpoints

- [ ] **Predict Revenue**
  ```
  POST /api/ml/predict-revenue
  Body: {"mineral_type": "copper", "prediction_period": 30}
  Expected: 200 OK with prediction
  ```

- [ ] **Fraud Detection**
  ```
  POST /api/ml/fraud-detection
  Body: {"report_id": 1}
  Expected: 200 OK with risk analysis
  ```

- [ ] **Get Predictions**
  ```
  GET /api/ml/predictions
  Expected: 200 OK with historical predictions
  ```

- [ ] **Model Performance**
  ```
  GET /api/ml/model-performance
  Expected: 200 OK with metrics
  ```

### 5. System Endpoints

- [ ] **Health Check**
  ```
  GET /health
  Expected: 200 OK with system status
  ```

---

## Common Test Scenarios

### Scenario 1: Complete User Flow

```bash
1. Register new user
2. Get user profile
3. Change password
4. Login with new password
5. Create production report
6. List reports to see new entry
```

### Scenario 2: Pagination Testing

```bash
1. List companies with page=1, per_page=5
2. Check pagination.total_pages
3. List companies with page=2
4. Verify has_next and has_prev flags
```

### Scenario 3: Filtering Testing

```bash
1. Create multiple production reports for different companies
2. Filter by company_id
3. Filter by date range
4. Filter by mineral_type
5. Combine multiple filters
```

### Scenario 4: Error Handling Testing

```bash
1. Try invalid JSON → Expect 400 validation error
2. Try protected endpoint without token → Expect 401
3. Try accessing with expired token → Expect 401
4. Try creating duplicate company → Expect 409
5. Try invalid email format → Expect 400 with field details
```

### Scenario 5: ML Predictions

```bash
1. Create several production reports for copper
2. Run revenue prediction for copper
3. Check confidence score and trend analysis
4. Create outlier report (very high quantity)
5. Run fraud detection → Expect high risk score
```

---

## Testing Tips

### For HTML Tester

1. **Keep Developer Console Open**
   - Press F12 to see detailed logs
   - Check for network errors

2. **Token Management**
   - Token is saved in localStorage
   - Survives page refresh
   - Click "Clear Token" to logout

3. **Copy Responses**
   - Responses are formatted JSON
   - Easy to copy and analyze

### For Postman

1. **Use Tests Tab**
   - Add assertions to verify responses
   - Example:
     ```javascript
     pm.test("Status is 200", function() {
       pm.response.to.have.status(200);
     });

     pm.test("Response has data", function() {
       const json = pm.response.json();
       pm.expect(json.success).to.be.true;
     });
     ```

2. **Use Pre-request Scripts**
   - Generate dynamic data
   - Example:
     ```javascript
     pm.variables.set("timestamp", new Date().toISOString());
     ```

3. **Chain Requests**
   - Use "Tests" to save response data for next request
   - Example:
     ```javascript
     const response = pm.response.json();
     pm.collectionVariables.set("company_id", response.data.id);
     ```

---

## Troubleshooting

### Issue: "Failed to fetch" or Connection Refused

**Solution:**
- Ensure backend is running: `python app.py`
- Check backend is on port 5000
- Verify no CORS errors in console

### Issue: "Invalid token" or "Token expired"

**Solution:**
- Login again to get new token
- Check token in localStorage/Postman variable
- Verify JWT_SECRET_KEY matches in backend

### Issue: 403 Forbidden on Create Company

**Solution:**
- This endpoint requires admin or regulator role
- Register user with role "admin" or "regulator"
- Default test user has "analyst" role

### Issue: Validation errors

**Solution:**
- Check request body matches schema exactly
- Verify required fields are present
- Check data types (number vs string)
- Review FRONTEND_INTEGRATION.md for schemas

### Issue: Empty pagination results

**Solution:**
- Database might be empty
- Create some test data first
- Check filter parameters aren't too restrictive

---

## Sample Test Data

### User Registration
```json
{
  "username": "admin_user",
  "email": "admin@zmis.gov.zm",
  "password": "AdminPass123",
  "role": "admin"
}
```

### Company Creation
```json
{
  "name": "First Quantum Minerals",
  "registration_number": "REG-2024-002",
  "contact_email": "contact@fqml.com.zm",
  "contact_phone": "+260211111111",
  "address": "Lusaka, Zambia",
  "status": "active"
}
```

### Production Report
```json
{
  "company_id": 1,
  "license_id": 1,
  "report_date": "2025-01-12",
  "mineral_type": "cobalt",
  "quantity_produced": 2500.0,
  "unit": "tonnes",
  "market_price": 45000.00
}
```

---

## Next Steps

After testing:

1. ✅ **Verify all endpoints work**
2. ✅ **Test error scenarios**
3. ✅ **Check response formats**
4. ✅ **Validate pagination**
5. ✅ **Test authentication flow**
6. ✅ **Share with frontend team**

---

## Support

- **Swagger Docs:** http://localhost:5000/api-docs
- **Frontend Guide:** FRONTEND_INTEGRATION.md
- **Enhancement Summary:** ENHANCEMENTS_SUMMARY.md

Happy Testing! 🚀
