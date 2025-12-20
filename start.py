#!/usr/bin/env python3
"""
ZMIS Backend Startup Script
Simple way to start the backend server
"""

import sys
import os
sys.path.append('backend')

from app import create_app

if __name__ == '__main__':
    app = create_app()
    print("🚀 Starting ZMIS Backend Server...")
    print("📍 Server: http://localhost:5000")
    print("📋 Health Check: http://localhost:5000/health")
    print("📖 API Docs: docs/API.md")
    
    app.run(host='0.0.0.0', port=5000, debug=True)
