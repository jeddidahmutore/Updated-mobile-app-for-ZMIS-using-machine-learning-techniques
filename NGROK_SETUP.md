# Ngrok Setup Guide for ZMIS Backend

This guide will help you expose your ZMIS Backend server to the internet using ngrok.

## What is Ngrok?

Ngrok is a tunneling service that creates a secure public URL for your local development server. This is useful for:
- Testing webhooks
- Sharing your app with others
- Testing on mobile devices
- Accessing your local server from anywhere

## Prerequisites

- ZMIS Backend server (Flask app running on port 5000)
- Internet connection
- Ngrok account (free tier available)

## Installation Steps

### Step 1: Download Ngrok

1. Visit [https://ngrok.com/download](https://ngrok.com/download)
2. Download the Windows version
3. Extract the `ngrok.exe` file to a folder (e.g., `C:\ngrok\`)

### Step 2: Add Ngrok to PATH (Optional but Recommended)

#### Option A: Add to System PATH
1. Press `Win + X` and select "System"
2. Click "Advanced system settings"
3. Click "Environment Variables"
4. Under "System variables", find and select "Path"
5. Click "Edit" and add the folder where you extracted ngrok (e.g., `C:\ngrok\`)
6. Click OK on all windows
7. Restart your terminal

#### Option B: Place in Project Directory
Simply copy `ngrok.exe` to your project root directory:
```
C:\Users\Jeph\Desktop\Jeddidah-sFinalYearProject-master\
```

### Step 3: Sign Up and Get Auth Token

1. Create a free account at [https://ngrok.com/signup](https://ngrok.com/signup)
2. After logging in, go to [https://dashboard.ngrok.com/get-started/your-authtoken](https://dashboard.ngrok.com/get-started/your-authtoken)
3. Copy your authtoken
4. Run this command in your terminal:
   ```bash
   ngrok config add-authtoken YOUR_AUTH_TOKEN_HERE
   ```

## Usage

### Method 1: Using the Startup Scripts (Recommended)

#### Windows Batch Script:
```bash
start_ngrok.bat
```

#### PowerShell Script:
```powershell
.\start_ngrok.ps1
```

### Method 2: Manual Command

```bash
ngrok http 5000
```

### Method 3: With Custom Domain (Paid Feature)

```bash
ngrok http 5000 --domain=your-custom-domain.ngrok.app
```

## Complete Workflow

### Terminal 1: Start the Backend Server
```bash
python start.py
```

You should see:
```
Starting ZMIS Backend Server...
Server: http://localhost:5000
Health Check: http://localhost:5000/health
API Docs: docs/API.md
```

### Terminal 2: Start Ngrok
```bash
start_ngrok.bat
```

Or manually:
```bash
ngrok http 5000
```

You should see output like:
```
ngrok

Session Status                online
Account                       your-email@example.com
Version                       3.x.x
Region                        United States (us)
Latency                       -
Web Interface                 http://127.0.0.1:4040
Forwarding                    https://xxxx-xx-xx-xxx-xxx.ngrok-free.app -> http://localhost:5000

Connections                   ttl     opn     rt1     rt5     p50     p90
                             0       0       0.00    0.00    0.00    0.00
```

## Important URLs

After starting ngrok, you'll get:

1. **Public URL**: `https://xxxx-xx-xx-xxx-xxx.ngrok-free.app`
   - This is your publicly accessible URL
   - Share this with others to access your backend

2. **Web Interface**: `http://127.0.0.1:4040`
   - View live request/response logs
   - Replay requests
   - Monitor traffic

## Testing Your Setup

Once ngrok is running, test your endpoints:

### Health Check
```bash
curl https://your-ngrok-url.ngrok-free.app/health
```

### API Documentation
Visit in browser:
```
https://your-ngrok-url.ngrok-free.app/swagger
```

## Updating Flutter App to Use Ngrok URL

When testing with the Flutter app, update the API base URL to your ngrok URL:

1. Find the API configuration in your Flutter app
2. Replace `http://localhost:5000` with `https://your-ngrok-url.ngrok-free.app`
3. Rebuild and run your Flutter app

## Security Considerations

- Ngrok URLs are public - anyone with the URL can access your server
- Free tier ngrok URLs change every time you restart ngrok
- Don't commit ngrok URLs to version control
- Use authentication on your endpoints
- Consider using ngrok's authentication features for added security

### Enable Ngrok Basic Auth (Optional)
```bash
ngrok http 5000 --basic-auth="username:password"
```

## Troubleshooting

### "ngrok: command not found"
- Ngrok is not installed or not in PATH
- Run the installation steps again
- Try placing ngrok.exe in the project directory

### "ERR_NGROK_108: You must sign up and install authtoken"
- You haven't added your auth token
- Run: `ngrok config add-authtoken YOUR_TOKEN`

### Connection Refused
- Make sure your Flask backend is running on port 5000
- Check if the port is already in use

### CORS Errors
- Update your Flask CORS configuration to allow the ngrok domain
- Check `backend/app/__init__.py` for CORS settings

## Advanced Usage

### Custom Subdomain (Paid Feature)
```bash
ngrok http 5000 --subdomain=myzmisapp
```

### Using Config File
Create `ngrok.yml`:
```yaml
version: "2"
authtoken: YOUR_AUTH_TOKEN
tunnels:
  zmis-backend:
    proto: http
    addr: 5000
    inspect: true
```

Start with config:
```bash
ngrok start zmis-backend
```

### Reserve a Static Domain (Paid Feature)
- Go to ngrok dashboard
- Reserve a domain
- Use it: `ngrok http 5000 --domain=your-static-domain.ngrok.app`

## Alternatives to Ngrok

If you need other options:
- **localtunnel**: Free, simpler, no signup required
- **serveo**: SSH-based tunneling
- **Cloudflare Tunnel**: Free, more complex setup
- **ngrok alternatives**: Pagekite, Burrow, etc.

## Support

For ngrok-specific issues:
- Documentation: [https://ngrok.com/docs](https://ngrok.com/docs)
- Support: [https://ngrok.com/support](https://ngrok.com/support)

For ZMIS Backend issues:
- Check project documentation
- Review backend logs
- Check `backend/app.py` configuration
