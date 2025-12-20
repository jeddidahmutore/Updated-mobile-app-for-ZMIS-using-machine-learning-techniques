-- Database Performance Optimization Indexes
-- Run this migration to add indexes for commonly queried fields

-- Users table indexes
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_username ON users(username);
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
CREATE INDEX IF NOT EXISTS idx_users_is_active ON users(is_active);
CREATE INDEX IF NOT EXISTS idx_users_created_at ON users(created_at DESC);

-- Mining companies table indexes
CREATE INDEX IF NOT EXISTS idx_companies_status ON mining_companies(status);
CREATE INDEX IF NOT EXISTS idx_companies_registration ON mining_companies(registration_number);
CREATE INDEX IF NOT EXISTS idx_companies_name ON mining_companies(name);
CREATE INDEX IF NOT EXISTS idx_companies_created_at ON mining_companies(created_at DESC);

-- Mining licenses table indexes
CREATE INDEX IF NOT EXISTS idx_licenses_company_id ON mining_licenses(company_id);
CREATE INDEX IF NOT EXISTS idx_licenses_license_number ON mining_licenses(license_number);
CREATE INDEX IF NOT EXISTS idx_licenses_status ON mining_licenses(status);
CREATE INDEX IF NOT EXISTS idx_licenses_mineral_type ON mining_licenses(mineral_type);
CREATE INDEX IF NOT EXISTS idx_licenses_expiry_date ON mining_licenses(expiry_date);
CREATE INDEX IF NOT EXISTS idx_licenses_issue_date ON mining_licenses(issue_date DESC);
-- Spatial index for geographic queries
CREATE INDEX IF NOT EXISTS idx_licenses_location ON mining_licenses USING GIST(location);

-- Production reports table indexes
CREATE INDEX IF NOT EXISTS idx_reports_company_id ON production_reports(company_id);
CREATE INDEX IF NOT EXISTS idx_reports_license_id ON production_reports(license_id);
CREATE INDEX IF NOT EXISTS idx_reports_report_date ON production_reports(report_date DESC);
CREATE INDEX IF NOT EXISTS idx_reports_mineral_type ON production_reports(mineral_type);
CREATE INDEX IF NOT EXISTS idx_reports_status ON production_reports(status);
CREATE INDEX IF NOT EXISTS idx_reports_submitted_by ON production_reports(submitted_by);
CREATE INDEX IF NOT EXISTS idx_reports_created_at ON production_reports(created_at DESC);
-- Composite index for common query pattern (company + date range)
CREATE INDEX IF NOT EXISTS idx_reports_company_date ON production_reports(company_id, report_date DESC);
-- Composite index for filtering by mineral type and date
CREATE INDEX IF NOT EXISTS idx_reports_mineral_date ON production_reports(mineral_type, report_date DESC);

-- Revenue predictions table indexes
CREATE INDEX IF NOT EXISTS idx_predictions_mineral_type ON revenue_predictions(mineral_type);
CREATE INDEX IF NOT EXISTS idx_predictions_prediction_date ON revenue_predictions(prediction_date DESC);
CREATE INDEX IF NOT EXISTS idx_predictions_created_at ON revenue_predictions(created_at DESC);
-- Composite index for filtering predictions by mineral and date
CREATE INDEX IF NOT EXISTS idx_predictions_mineral_created ON revenue_predictions(mineral_type, created_at DESC);

-- Add comments for documentation
COMMENT ON INDEX idx_users_email IS 'Index for user login by email';
COMMENT ON INDEX idx_reports_company_date IS 'Composite index for company production reports by date range';
COMMENT ON INDEX idx_licenses_location IS 'Spatial index for geographic queries on license locations';
