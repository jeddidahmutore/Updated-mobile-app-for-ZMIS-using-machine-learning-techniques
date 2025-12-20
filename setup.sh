#!/bin/bash

# ZMIS Backend Setup Script

echo "Setting up ZMIS Backend..."

# Create virtual environment
echo "Creating virtual environment..."
cd backend
python3 -m venv venv
source venv/bin/activate

# Install dependencies
echo "Installing Python dependencies..."
pip install -r requirements.txt

# Copy environment file
echo "Setting up environment configuration..."
if [ ! -f .env ]; then
    cp .env.example .env
    echo "Created .env file. Please update with your configuration."
fi

# Make sure PostgreSQL is running
echo "Checking PostgreSQL connection..."
python3 -c "
from config.database import test_connection
if test_connection():
    print('Database connection successful!')
else:
    print('Database connection failed. Please check your PostgreSQL setup.')
"

echo "Setup complete!"
echo ""
echo "To start the development server:"
echo "1. cd backend"
echo "2. source venv/bin/activate"
echo "3. python app.py"
echo ""
echo "Or use Docker:"
echo "docker-compose up"
