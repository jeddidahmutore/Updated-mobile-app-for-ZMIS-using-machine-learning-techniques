"""
Database Setup Script for ZMIS
Creates PostgreSQL user, database, tables, and sample data
"""

import psycopg2
from psycopg2.extras import RealDictCursor
from werkzeug.security import generate_password_hash
from datetime import datetime, timedelta
import random

def create_database_and_user():
    """Create database and user using postgres superuser"""
    print("Step 1: Creating database and user...")

    # Connect as postgres superuser (default)
    # You may need to adjust password or use peer authentication
    try:
        conn = psycopg2.connect(
            host='localhost',
            database='postgres',
            user='postgres',
            password='postgres',  # Change this to your postgres password
            port='5432'
        )
        conn.autocommit = True
        cursor = conn.cursor()

        # Create user
        try:
            cursor.execute("CREATE USER zmis_user WITH PASSWORD 'zmis_password';")
            print("  ✓ Created user: zmis_user")
        except psycopg2.Error as e:
            if 'already exists' in str(e):
                print("  ✓ User zmis_user already exists")
            else:
                raise e

        # Create database
        try:
            cursor.execute("CREATE DATABASE zmis_db OWNER zmis_user;")
            print("  ✓ Created database: zmis_db")
        except psycopg2.Error as e:
            if 'already exists' in str(e):
                print("  ✓ Database zmis_db already exists")
            else:
                raise e

        # Grant privileges
        cursor.execute("GRANT ALL PRIVILEGES ON DATABASE zmis_db TO zmis_user;")
        print("  ✓ Granted privileges to zmis_user")

        cursor.close()
        conn.close()

        return True

    except psycopg2.Error as e:
        print(f"  ✗ Error: {e}")
        print("\n  Please run this SQL manually in pgAdmin or psql:")
        print("  -------------------------------------------")
        print("  CREATE USER zmis_user WITH PASSWORD 'zmis_password';")
        print("  CREATE DATABASE zmis_db OWNER zmis_user;")
        print("  GRANT ALL PRIVILEGES ON DATABASE zmis_db TO zmis_user;")
        print("  -------------------------------------------")
        return False

def create_tables():
    """Create all required tables"""
    print("\nStep 2: Creating tables...")

    conn = psycopg2.connect(
        host='localhost',
        database='zmis_db',
        user='zmis_user',
        password='zmis_password',
        port='5432'
    )
    cursor = conn.cursor()

    # Users table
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
    print("  ✓ Created users table")

    # Mining companies table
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
    print("  ✓ Created mining_companies table")

    # Production reports table
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS production_reports (
            id SERIAL PRIMARY KEY,
            company_id INTEGER REFERENCES mining_companies(id),
            report_date DATE NOT NULL,
            mineral_type VARCHAR(50) NOT NULL,
            quantity_produced DECIMAL(15,2) NOT NULL,
            unit VARCHAR(20) DEFAULT 'MT',
            market_price DECIMAL(15,2) NOT NULL,
            total_value DECIMAL(20,2),
            royalty_due DECIMAL(20,2),
            royalty_paid DECIMAL(20,2) DEFAULT 0,
            status VARCHAR(20) DEFAULT 'pending',
            submitted_by INTEGER REFERENCES users(id),
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        );
    """)
    print("  ✓ Created production_reports table")

    # Revenue predictions table
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS revenue_predictions (
            id SERIAL PRIMARY KEY,
            prediction_date DATE NOT NULL,
            mineral_type VARCHAR(50),
            predicted_revenue DECIMAL(20,2),
            confidence_score DECIMAL(5,4),
            actual_revenue DECIMAL(20,2),
            model_version VARCHAR(50),
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        );
    """)
    print("  ✓ Created revenue_predictions table")

    conn.commit()
    cursor.close()
    conn.close()

def create_sample_data():
    """Create sample users, companies, and reports"""
    print("\nStep 3: Creating sample data...")

    conn = psycopg2.connect(
        host='localhost',
        database='zmis_db',
        user='zmis_user',
        password='zmis_password',
        port='5432'
    )
    cursor = conn.cursor(cursor_factory=RealDictCursor)

    # Create users
    users = [
        ('admin', 'admin@zmis.gov.zm', 'Admin123!', 'admin'),
        ('regulator', 'regulator@zmis.gov.zm', 'Regulator123!', 'regulator'),
        ('analyst', 'analyst@zmis.gov.zm', 'Analyst123!', 'analyst'),
        ('inspector', 'inspector@zmis.gov.zm', 'Inspector123!', 'inspector'),
    ]

    user_ids = {}
    for username, email, password, role in users:
        password_hash = generate_password_hash(password)
        try:
            cursor.execute("""
                INSERT INTO users (username, email, password_hash, role)
                VALUES (%s, %s, %s, %s)
                ON CONFLICT (email) DO NOTHING
                RETURNING id
            """, (username, email, password_hash, role))
            result = cursor.fetchone()
            if result:
                user_ids[username] = result['id']
                print(f"  ✓ Created user: {username} ({role}) - Password: {password}")
            else:
                cursor.execute("SELECT id FROM users WHERE email = %s", (email,))
                user_ids[username] = cursor.fetchone()['id']
                print(f"  ✓ User {username} already exists")
        except Exception as e:
            print(f"  ✗ Error creating user {username}: {e}")

    # Create mining companies
    companies = [
        ('Kansanshi Mining PLC', 'KMP-2015-001', 'info@kansanshi.zm', '+260-97-1234567'),
        ('Mopani Copper Mines', 'MCM-2010-002', 'contact@mopani.zm', '+260-97-2345678'),
        ('Konkola Copper Mines', 'KCM-2008-003', 'admin@konkola.zm', '+260-97-3456789'),
        ('Lumwana Mining Company', 'LMC-2012-004', 'info@lumwana.zm', '+260-97-4567890'),
        ('Chambishi Metals PLC', 'CMP-2018-005', 'office@chambishi.zm', '+260-97-5678901'),
    ]

    company_ids = []
    for name, reg_num, email, phone in companies:
        try:
            cursor.execute("""
                INSERT INTO mining_companies (name, registration_number, contact_email, contact_phone, status)
                VALUES (%s, %s, %s, %s, 'active')
                ON CONFLICT (registration_number) DO NOTHING
                RETURNING id
            """, (name, reg_num, email, phone))
            result = cursor.fetchone()
            if result:
                company_ids.append(result['id'])
                print(f"  ✓ Created company: {name}")
            else:
                cursor.execute("SELECT id FROM mining_companies WHERE registration_number = %s", (reg_num,))
                company_ids.append(cursor.fetchone()['id'])
                print(f"  ✓ Company {name} already exists")
        except Exception as e:
            print(f"  ✗ Error creating company {name}: {e}")

    # Create production reports (including PENDING ones)
    minerals = ['Copper', 'Cobalt', 'Gold', 'Emerald', 'Manganese']
    statuses = ['pending', 'pending', 'pending', 'pending', 'pending', 'approved', 'approved', 'approved', 'rejected']

    print(f"\n  Creating production reports...")
    for i in range(15):
        company_id = random.choice(company_ids)
        mineral = random.choice(minerals)
        status = random.choice(statuses)

        # Random values
        quantity = round(random.uniform(50, 300), 2)

        # Realistic prices by mineral
        prices = {
            'Copper': random.uniform(8000, 9500),
            'Cobalt': random.uniform(30000, 45000),
            'Gold': random.uniform(55000, 65000),
            'Emerald': random.uniform(2000, 5000),
            'Manganese': random.uniform(1500, 2500)
        }
        price = round(prices[mineral], 2)

        total_value = round(quantity * price, 2)
        royalty_due = round(total_value * 0.06, 2)  # 6% royalty

        # Simulate some underpayments for fraud detection testing
        if random.random() < 0.3:  # 30% underpay
            royalty_paid = round(royalty_due * random.uniform(0.7, 0.95), 2)
        else:
            royalty_paid = royalty_due

        report_date = datetime.now().date() - timedelta(days=random.randint(0, 60))

        try:
            cursor.execute("""
                INSERT INTO production_reports
                (company_id, report_date, mineral_type, quantity_produced, unit,
                 market_price, total_value, royalty_due, royalty_paid, status, submitted_by)
                VALUES (%s, %s, %s, %s, 'MT', %s, %s, %s, %s, %s, %s)
            """, (
                company_id, report_date, mineral, quantity, price,
                total_value, royalty_due, royalty_paid, status,
                user_ids.get('analyst', 1)
            ))
        except Exception as e:
            print(f"  ✗ Error creating report: {e}")

    conn.commit()

    # Count reports by status
    cursor.execute("SELECT status, COUNT(*) as count FROM production_reports GROUP BY status")
    report_counts = cursor.fetchall()
    print(f"\n  Report Summary:")
    for r in report_counts:
        print(f"    - {r['status']}: {r['count']} reports")

    cursor.close()
    conn.close()

def main():
    print("=" * 50)
    print("ZMIS Database Setup Script")
    print("=" * 50)

    # Step 1: Create database and user
    if not create_database_and_user():
        print("\n⚠️  Please create the database manually, then run this script again.")
        print("    Or update the postgres password in this script (line 25).")
        return

    # Step 2: Create tables
    create_tables()

    # Step 3: Add sample data
    create_sample_data()

    print("\n" + "=" * 50)
    print("✓ DATABASE SETUP COMPLETE!")
    print("=" * 50)
    print("\nTest Users Created:")
    print("  - admin@zmis.gov.zm / Admin123! (admin role)")
    print("  - regulator@zmis.gov.zm / Regulator123! (regulator role)")
    print("  - analyst@zmis.gov.zm / Analyst123! (analyst role)")
    print("  - inspector@zmis.gov.zm / Inspector123! (inspector role)")
    print("\nNow restart your Flask server and test the app!")

if __name__ == "__main__":
    main()
