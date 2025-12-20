import psycopg2
from psycopg2.extras import RealDictCursor
import os
from contextlib import contextmanager

# Database configuration
DB_CONFIG = {
    'host': os.getenv('DB_HOST', 'localhost'),
    'database': os.getenv('DB_NAME', 'zmis_db'),
    'user': os.getenv('DB_USER', 'zmis_user'),
    'password': os.getenv('DB_PASSWORD', 'zmis_password'),
    'port': os.getenv('DB_PORT', '5432')
}

def get_db_connection():
    """Get database connection"""
    try:
        conn = psycopg2.connect(**DB_CONFIG)
        return conn
    except psycopg2.Error as e:
        print(f"Database connection error: {e}")
        return None

@contextmanager
def get_db_cursor():
    """Context manager for database operations"""
    conn = get_db_connection()
    if conn:
        try:
            cursor = conn.cursor(cursor_factory=RealDictCursor)
            yield cursor
            conn.commit()
        except Exception as e:
            conn.rollback()
            raise e
        finally:
            cursor.close()
            conn.close()
    else:
        raise Exception("Could not establish database connection")

def init_db():
    """Initialize database with required tables"""
    # Try to enable PostGIS in separate transaction (optional)
    try:
        conn = get_db_connection()
        conn.autocommit = True
        with conn.cursor() as cur:
            cur.execute("CREATE EXTENSION IF NOT EXISTS postgis;")
            print("PostGIS extension enabled")
        conn.close()
    except Exception as e:
        print(f"PostGIS not available (optional): {e}")

    # Create tables in main transaction
    with get_db_cursor() as cursor:
        
        # Create users table
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS users (
                id SERIAL PRIMARY KEY,
                username VARCHAR(50) UNIQUE NOT NULL,
                email VARCHAR(100) UNIQUE NOT NULL,
                password_hash VARCHAR(255) NOT NULL,
                role VARCHAR(20) DEFAULT 'analyst',
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                is_active BOOLEAN DEFAULT TRUE
            );
        """)
        
        # Create mining_companies table
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS mining_companies (
                id SERIAL PRIMARY KEY,
                name VARCHAR(200) NOT NULL,
                registration_number VARCHAR(50) UNIQUE NOT NULL,
                contact_email VARCHAR(100),
                contact_phone VARCHAR(20),
                address TEXT,
                status VARCHAR(20) DEFAULT 'active',
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        """)
        
        # Create mining_licenses table
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS mining_licenses (
                id SERIAL PRIMARY KEY,
                license_number VARCHAR(50) UNIQUE NOT NULL,
                company_id INTEGER REFERENCES mining_companies(id),
                license_type VARCHAR(50) NOT NULL,
                mineral_type VARCHAR(100),
                issue_date DATE NOT NULL,
                expiry_date DATE NOT NULL,
                status VARCHAR(20) DEFAULT 'active',
                location TEXT,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        """)
        
        # Create production_reports table
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS production_reports (
                id SERIAL PRIMARY KEY,
                company_id INTEGER REFERENCES mining_companies(id),
                license_id INTEGER REFERENCES mining_licenses(id),
                report_date DATE NOT NULL,
                mineral_type VARCHAR(100) NOT NULL,
                quantity_produced DECIMAL(15,2) NOT NULL,
                unit VARCHAR(20) NOT NULL,
                market_price DECIMAL(10,2),
                total_value DECIMAL(15,2),
                royalty_due DECIMAL(15,2),
                royalty_paid DECIMAL(15,2),
                status VARCHAR(20) DEFAULT 'pending',
                submitted_by INTEGER REFERENCES users(id),
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        """)
        
        # Create revenue_predictions table
        cursor.execute("""
            CREATE TABLE IF NOT EXISTS revenue_predictions (
                id SERIAL PRIMARY KEY,
                prediction_date DATE NOT NULL,
                mineral_type VARCHAR(100) NOT NULL,
                predicted_revenue DECIMAL(15,2) NOT NULL,
                confidence_score DECIMAL(5,4),
                model_version VARCHAR(20),
                actual_revenue DECIMAL(15,2),
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        """)

        print("Database tables created successfully!")

    # Create indexes for performance optimization (after tables are committed)
    create_indexes()
    print("Database initialized successfully!")

def create_indexes():
    """Create database indexes for performance optimization"""
    with get_db_cursor() as cursor:
        # Users table indexes
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_users_username ON users(username);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_users_is_active ON users(is_active);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_users_created_at ON users(created_at DESC);")

        # Mining companies table indexes
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_companies_status ON mining_companies(status);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_companies_registration ON mining_companies(registration_number);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_companies_name ON mining_companies(name);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_companies_created_at ON mining_companies(created_at DESC);")

        # Mining licenses table indexes
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_licenses_company_id ON mining_licenses(company_id);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_licenses_license_number ON mining_licenses(license_number);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_licenses_status ON mining_licenses(status);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_licenses_mineral_type ON mining_licenses(mineral_type);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_licenses_expiry_date ON mining_licenses(expiry_date);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_licenses_issue_date ON mining_licenses(issue_date DESC);")
        # Location is TEXT, use regular btree index instead of GIST
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_licenses_location ON mining_licenses(location);")

        # Production reports table indexes
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_reports_company_id ON production_reports(company_id);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_reports_license_id ON production_reports(license_id);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_reports_report_date ON production_reports(report_date DESC);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_reports_mineral_type ON production_reports(mineral_type);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_reports_status ON production_reports(status);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_reports_submitted_by ON production_reports(submitted_by);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_reports_created_at ON production_reports(created_at DESC);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_reports_company_date ON production_reports(company_id, report_date DESC);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_reports_mineral_date ON production_reports(mineral_type, report_date DESC);")

        # Revenue predictions table indexes
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_predictions_mineral_type ON revenue_predictions(mineral_type);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_predictions_prediction_date ON revenue_predictions(prediction_date DESC);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_predictions_created_at ON revenue_predictions(created_at DESC);")
        cursor.execute("CREATE INDEX IF NOT EXISTS idx_predictions_mineral_created ON revenue_predictions(mineral_type, created_at DESC);")

        print("Database indexes created successfully!")

def test_connection():
    """Test database connection"""
    try:
        with get_db_cursor() as cursor:
            cursor.execute("SELECT version();")
            version = cursor.fetchone()
            print(f"Connected to: {version['version']}")
            return True
    except Exception as e:
        print(f"Connection test failed: {e}")
        return False
