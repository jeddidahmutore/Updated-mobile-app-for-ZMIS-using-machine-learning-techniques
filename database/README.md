# ZMIS Database

PostgreSQL database with PostGIS extension for spatial data.

## 🏗️ Setup

### Prerequisites
- PostgreSQL 12+
- PostGIS extension

### Installation

1. **Create database:**
```bash
psql -U postgres -f setup.sql
```

2. **Verify setup:**
```bash
psql -U zmis_user -d zmis_db -c "SELECT version();"
```

## 📊 Schema

### Core Tables
- `users` - System users (admin, regulator, analyst)
- `mining_companies` - Registered mining companies
- `mining_licenses` - Mining licenses and permits
- `production_reports` - Daily/monthly production data
- `revenue_predictions` - ML model predictions

### Spatial Features
- License boundaries (POLYGON)
- Mine locations (POINT)
- PostGIS spatial queries

## 🔧 Configuration

Default credentials:
- **Database**: zmis_db
- **User**: zmis_user
- **Password**: zmis_password

Change in production!
