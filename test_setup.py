#!/usr/bin/env python3

import sys
import os

# Add backend to path
sys.path.append('backend')

def test_imports():
    """Test if all modules can be imported"""
    try:
        from app import create_app
        print("✓ Flask app imports successfully")
        
        from config.database import get_db_connection
        print("✓ Database config imports successfully")
        
        app = create_app()
        print("✓ Flask app creates successfully")
        
        print("\n🎉 ZMIS Backend setup is working!")
        return True
        
    except Exception as e:
        print(f"❌ Error: {e}")
        return False

if __name__ == "__main__":
    test_imports()
