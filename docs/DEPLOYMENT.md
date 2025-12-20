# ZMIS Deployment Guide

## 🐳 Docker Deployment (Recommended)

### Development
```bash
docker-compose up
```

### Production
```bash
docker-compose -f docker-compose.prod.yml up -d
```

## 🖥️ Manual Deployment

### Prerequisites
- Python 3.11+
- PostgreSQL 12+ with PostGIS
- 2GB+ RAM
- 10GB+ storage

### Steps

1. **Clone repository**
```bash
git clone <repo-url>
cd zmis
```

2. **Setup backend**
```bash
cd backend
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

3. **Configure database**
```bash
# Create database
psql -U postgres -f ../database/setup.sql

# Update .env file
cp .env.example .env
# Edit database credentials
```

4. **Start server**
```bash
python app.py
```

## 🔧 Environment Variables

### Required
```env
DB_HOST=localhost
DB_NAME=zmis_db
DB_USER=zmis_user
DB_PASSWORD=secure_password
JWT_SECRET_KEY=random_secret_key
```

### Optional
```env
FLASK_ENV=production
PORT=5000
```

## 🔒 Security Checklist

- [ ] Change default database password
- [ ] Generate secure JWT secret key
- [ ] Enable HTTPS in production
- [ ] Configure firewall rules
- [ ] Set up database backups
- [ ] Enable logging and monitoring
