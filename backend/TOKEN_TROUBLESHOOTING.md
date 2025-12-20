# Token Authentication Troubleshooting Guide

## Problem
Tokens generated during login/registration are being rejected as "Invalid token" when used with protected endpoints.

## Solution Steps

### Step 1: Clear Old Tokens
1. Open `api-tester.html` in your browser
2. Click the **"🗑️ Clear Token"** button at the top
3. This removes any old tokens from before the server restart

### Step 2: Refresh the Page
1. Click the **"🔄 Refresh Page"** button (or press F5)
2. This ensures the JavaScript has a clean state

### Step 3: Login with Admin User
1. Go to the **"🔐 Authentication"** tab
2. Use the **"Login"** section (NOT Register)
3. The form should already have these credentials:
   - **Email**: `admin@zmis.gov.zm`
   - **Password**: `Admin123!`
4. Click **"Login & Save Token"**
5. You should see a success message with the token

### Step 4: Verify Token is Saved
1. Click the **"👁️ Show Token"** button at the top
2. You should see a token preview in an alert
3. Check your browser console (F12) to see the full token

### Step 5: Test Protected Endpoints
1. Click **"Get Profile"** in the Authentication tab
2. It should now work and show your admin profile

## Why This Happens

The issue occurs when:
1. You have an old token cached in browser localStorage from before the server was restarted
2. The old token was signed with a different JWT secret
3. The current server can't validate tokens from before the restart

## Quick Fix Commands

If the HTML page doesn't work, test directly with curl:

```bash
# Get fresh token
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username_or_email": "admin@zmis.gov.zm", "password": "Admin123!"}'

# Copy the access_token from the response, then test:
curl -X GET http://localhost:5000/api/auth/profile \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

## New Features Added

### Show Token Button (👁️)
- Shows a preview of your current token
- Logs full token to browser console
- Helps verify which token is being used

### Refresh Page Button (🔄)
- Quick way to reload the page with a clean state
- Clears JavaScript variables

### Enhanced Token Logging
- Login/Register now log when tokens are saved
- Check browser console (F12) to see token operations

## Testing Checklist

- [ ] Clear old tokens (🗑️ button)
- [ ] Refresh page (🔄 button or F5)
- [ ] Login with admin credentials
- [ ] Verify token saved (👁️ button)
- [ ] Test Get Profile endpoint
- [ ] If successful, test other protected endpoints

## Still Not Working?

If it still fails after following these steps:

1. **Check Backend Logs**:
   Look for JWT errors in the terminal where `python app.py` is running

2. **Restart Backend**:
   ```bash
   # Kill the backend
   pkill -f "python app.py"

   # Start it again
   cd /home/kaps100/Jays_Project/backend
   source venv/bin/activate
   python app.py
   ```

3. **Clear Browser Cache**:
   - Press Ctrl+Shift+Delete
   - Clear "Cached images and files"
   - Clear "Cookies and other site data"

4. **Try Incognito Mode**:
   - Open browser in incognito/private mode
   - Load api-tester.html
   - Login fresh without cached data

## Expected Behavior

**Successful Login Flow**:
1. Login → Returns 200 status with access_token
2. Token saved to localStorage
3. Token status shows "🔑 Token: Loaded" (green)
4. Get Profile → Returns 200 status with user data
5. All protected endpoints work

**Failed Login Flow** (what you saw):
1. Login → Returns 200 with token ✓
2. Token appears to save ✓
3. Get Profile → Returns 401 "Invalid token" ✗

This happens because you're using a token from before the server restart.

## Permanent Fix

To avoid this in the future, you can set a permanent JWT secret in your environment:

```bash
export JWT_SECRET_KEY="your-secret-key-here-keep-it-secret"
```

Then restart the backend. Now tokens will remain valid across server restarts as long as the secret doesn't change.

---

**TL;DR**: Clear token (🗑️), Refresh page (🔄), Login again with admin@zmis.gov.zm / Admin123!
