-- ZMIS Database Setup Script
-- Run this script to set up the PostgreSQL database for ZMIS

-- Create database and user
CREATE DATABASE zmis_db;
CREATE USER zmis_user WITH PASSWORD 'zmis_password';
GRANT ALL PRIVILEGES ON DATABASE zmis_db TO zmis_user;

-- Connect to the database
\c zmis_db;

-- Enable PostGIS extension
CREATE EXTENSION IF NOT EXISTS postgis;

-- Grant permissions to user
GRANT ALL ON SCHEMA public TO zmis_user;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO zmis_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO zmis_user;
