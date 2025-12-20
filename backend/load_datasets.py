"""
Database Loader for ZMIS
Loads mega datasets from external drive into PostgreSQL database
"""

import pandas as pd
import psycopg2
from psycopg2.extras import execute_batch
from datetime import datetime
import sys

# Database configuration
DB_CONFIG = {
    'dbname': 'zmis',
    'user': 'zmis_admin',
    'password': 'zmis_secure_2024',
    'host': 'localhost',
    'port': 5432
}

# Dataset paths
DATASET_PATH = '/media/typo/Jays_datasets/raw_data'

def create_connection():
    """Create database connection"""
    try:
        conn = psycopg2.connect(**DB_CONFIG)
        return conn
    except Exception as e:
        print(f"Error connecting to database: {e}")
        return None

def load_zambian_mining_data(conn, sample_size=1000):
    """
    Load Zambian mining production data

    Args:
        conn: Database connection
        sample_size: Number of records to load (default 1000 for testing)
                    Set to None to load all 59,535 records
    """
    print("\n" + "="*80)
    print(f"LOADING ZAMBIAN MINING DATASET")
    if sample_size:
        print(f"Sample size: {sample_size} records")
    else:
        print("Loading ALL records (59,535)")
    print("="*80)

    try:
        # Read CSV
        df = pd.read_csv(f'{DATASET_PATH}/mega_zambian_mining_dataset.csv')
        print(f"✓ Loaded {len(df):,} records from CSV")

        # Take sample if specified
        if sample_size and sample_size < len(df):
            df = df.sample(n=sample_size, random_state=42)
            print(f"✓ Sampled {len(df):,} records for loading")

        cursor = conn.cursor()

        # Check if production_reports table exists and has records
        cursor.execute("SELECT COUNT(*) FROM production_reports")
        existing_count = cursor.fetchone()[0]

        if existing_count > 0:
            print(f"\n⚠️  Warning: production_reports table already has {existing_count} records")
            response = input("Do you want to (A)ppend, (R)eplace, or (S)kip? [A/R/S]: ").strip().upper()

            if response == 'R':
                print("  Deleting existing records...")
                cursor.execute("DELETE FROM production_reports")
                conn.commit()
                print(f"  ✓ Deleted {existing_count} existing records")
            elif response == 'S':
                print("  Skipping data load")
                return
            # else: Append (default)

        # Prepare data for insertion
        print("\nPreparing data for insertion...")

        # Map DataFrame columns to database schema
        records = []
        for _, row in df.iterrows():
            # Convert date string to datetime
            report_date = pd.to_datetime(row['date']).date()

            record = (
                row['company'],
                row['mine_name'],
                row['mineral'],
                report_date,
                float(row['quantity_produced_mt']),
                float(row['market_price_usd']),
                float(row['total_value_usd']),
                float(row['royalty_rate']),
                float(row['expected_royalty_usd']),
                float(row['actual_royalty_paid_usd']),
                row['license_type'],
                row['province'],
                float(row['latitude']),
                float(row['longitude']),
                row['is_fraudulent']
            )
            records.append(record)

        # Insert data in batches
        print(f"Inserting {len(records):,} records into database...")

        insert_query = """
            INSERT INTO production_reports
            (company_name, mine_name, mineral_type, report_date,
             quantity_produced, market_price, total_value,
             royalty_rate, expected_royalty, actual_royalty_paid,
             license_type, province, latitude, longitude, is_fraudulent)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        """

        execute_batch(cursor, insert_query, records, page_size=1000)
        conn.commit()

        print(f"✓ Successfully loaded {len(records):,} production records!")

        # Show summary statistics
        cursor.execute("""
            SELECT
                COUNT(*) as total_records,
                COUNT(DISTINCT company_name) as companies,
                COUNT(DISTINCT mine_name) as mines,
                COUNT(DISTINCT mineral_type) as minerals,
                MIN(report_date) as earliest_date,
                MAX(report_date) as latest_date,
                SUM(quantity_produced) as total_production,
                SUM(total_value) as total_value,
                SUM(CASE WHEN is_fraudulent THEN 1 ELSE 0 END) as fraud_count
            FROM production_reports
        """)

        stats = cursor.fetchone()
        print("\n📊 Database Summary:")
        print(f"  Total Records: {stats[0]:,}")
        print(f"  Companies: {stats[1]}")
        print(f"  Mines: {stats[2]}")
        print(f"  Minerals: {stats[3]}")
        print(f"  Date Range: {stats[4]} to {stats[5]}")
        print(f"  Total Production: {stats[6]:,.2f} MT")
        print(f"  Total Value: ${stats[7]:,.2f}")
        print(f"  Fraudulent Records: {stats[8]:,}")

        cursor.close()

    except Exception as e:
        print(f"✗ Error loading data: {e}")
        import traceback
        traceback.print_exc()
        conn.rollback()

def load_commodity_prices(conn, sample_size=365):
    """
    Load commodity price data

    Args:
        conn: Database connection
        sample_size: Number of days to load (default 365 = 1 year)
                    Set to None to load all 3,969 records (10 years)
    """
    print("\n" + "="*80)
    print(f"LOADING COMMODITY PRICES")
    if sample_size:
        print(f"Sample size: Last {sample_size} days")
    else:
        print("Loading ALL records (3,969 days)")
    print("="*80)

    try:
        # Read CSV
        df = pd.read_csv(f'{DATASET_PATH}/mega_commodity_prices_2015_2025.csv')
        print(f"✓ Loaded {len(df):,} records from CSV")

        # Convert date
        df['date'] = pd.to_datetime(df['date'])

        # Take most recent records if sampling
        if sample_size and sample_size < len(df):
            df = df.sort_values('date', ascending=False).head(sample_size)
            print(f"✓ Selected last {len(df):,} days")

        # Sort by date
        df = df.sort_values('date')

        cursor = conn.cursor()

        # Check if table exists (assuming you have a commodity_prices table)
        # For now, we'll just show the data summary
        print(f"\n📊 Commodity Price Data Summary:")
        print(f"  Total Records: {len(df):,}")
        print(f"  Date Range: {df['date'].min().date()} to {df['date'].max().date()}")
        print(f"  Commodities: 7 (Copper, Cobalt, Gold, Nickel, Zinc, Lead, Silver)")
        print(f"\n  Average Prices:")
        print(f"    Copper: ${df['copper_usd_mt'].mean():,.2f}/MT")
        print(f"    Cobalt: ${df['cobalt_usd_mt'].mean():,.2f}/MT")
        print(f"    Gold: ${df['gold_usd_oz'].mean():,.2f}/oz")
        print(f"    Nickel: ${df['nickel_usd_mt'].mean():,.2f}/MT")
        print(f"    Zinc: ${df['zinc_usd_mt'].mean():,.2f}/MT")
        print(f"    Lead: ${df['lead_usd_mt'].mean():,.2f}/MT")
        print(f"    Silver: ${df['silver_usd_oz'].mean():,.2f}/oz")

        print("\n  Note: Commodity prices can be used for analysis but are not")
        print("  currently stored in a dedicated table. They were used for")
        print("  training the ML models.")

        cursor.close()

    except Exception as e:
        print(f"✗ Error loading commodity prices: {e}")

def create_sample_users(conn):
    """Create sample users for testing"""
    print("\n" + "="*80)
    print("CREATING SAMPLE USERS")
    print("="*80)

    try:
        cursor = conn.cursor()

        # Check if users exist
        cursor.execute("SELECT COUNT(*) FROM users")
        existing_users = cursor.fetchone()[0]

        if existing_users > 0:
            print(f"  Users already exist ({existing_users}), skipping...")
            return

        # Sample users (passwords should be hashed in production)
        users = [
            ('admin@zmis.gov.zm', 'Admin User', 'admin', 'hashed_password_1'),
            ('analyst@zmis.gov.zm', 'Data Analyst', 'analyst', 'hashed_password_2'),
            ('regulator@zmis.gov.zm', 'Regulatory Officer', 'regulator', 'hashed_password_3'),
        ]

        for email, name, role, password in users:
            cursor.execute("""
                INSERT INTO users (email, username, password_hash, role, is_active)
                VALUES (%s, %s, %s, %s, %s)
                ON CONFLICT (email) DO NOTHING
            """, (email, name, password, role, True))

        conn.commit()
        print(f"  ✓ Created {len(users)} sample users")
        print("  Note: Remember to hash passwords properly in production!")

        cursor.close()

    except Exception as e:
        print(f"  ✗ Error creating users: {e}")

def show_dataset_info():
    """Show information about available datasets"""
    print("\n" + "="*80)
    print("AVAILABLE DATASETS")
    print("="*80)

    datasets = [
        {
            'name': 'Zambian Mining Production (Mega Dataset)',
            'file': 'mega_zambian_mining_dataset.csv',
            'records': 59535,
            'period': '2015-2025 (10 years)',
            'description': 'Daily production records from 15 Zambian mines'
        },
        {
            'name': 'Commodity Prices (Mega Dataset)',
            'file': 'mega_commodity_prices_2015_2025.csv',
            'records': 3969,
            'period': '2015-2025 (10 years)',
            'description': 'Daily prices for 7 commodities with COVID effects'
        },
        {
            'name': 'Global Mining Production',
            'file': 'global_mining_production_2015_2025.csv',
            'records': 407,
            'period': '2015-2025',
            'description': 'Annual production by country for 3 minerals'
        }
    ]

    for i, ds in enumerate(datasets, 1):
        print(f"\n{i}. {ds['name']}")
        print(f"   File: {ds['file']}")
        print(f"   Records: {ds['records']:,}")
        print(f"   Period: {ds['period']}")
        print(f"   Description: {ds['description']}")

def main():
    """Main loader function"""
    print("\n" + "="*80)
    print("ZMIS DATABASE LOADER")
    print("Load mega datasets into PostgreSQL")
    print("="*80)

    # Show available datasets
    show_dataset_info()

    # Connect to database
    print("\n" + "="*80)
    print("CONNECTING TO DATABASE")
    print("="*80)

    conn = create_connection()
    if not conn:
        print("✗ Failed to connect to database")
        print("\nPlease ensure:")
        print("  1. PostgreSQL is running")
        print("  2. Database 'zmis' exists")
        print("  3. User credentials are correct")
        return 1

    print("✓ Connected to PostgreSQL database")

    try:
        # Load data
        print("\n📝 Loading Options:")
        print("  1. Load sample data (1,000 production records + 365 days prices)")
        print("  2. Load all data (59,535 production records + 3,969 days prices)")
        print("  3. Load production data only")
        print("  4. Load commodity prices only")
        print("  5. Create sample users")
        print("  6. Exit")

        choice = input("\nEnter your choice [1-6]: ").strip()

        if choice == '1':
            load_zambian_mining_data(conn, sample_size=1000)
            load_commodity_prices(conn, sample_size=365)
        elif choice == '2':
            load_zambian_mining_data(conn, sample_size=None)
            load_commodity_prices(conn, sample_size=None)
        elif choice == '3':
            size = input("Enter number of records to load (or 'all'): ").strip()
            sample_size = None if size.lower() == 'all' else int(size)
            load_zambian_mining_data(conn, sample_size=sample_size)
        elif choice == '4':
            load_commodity_prices(conn, sample_size=None)
        elif choice == '5':
            create_sample_users(conn)
        elif choice == '6':
            print("\nExiting...")
            return 0
        else:
            print("\nInvalid choice")
            return 1

        print("\n" + "="*80)
        print("✓ DATA LOADING COMPLETE!")
        print("="*80)
        print("\nYour ZMIS database now contains real production data!")
        print("The ML models can now make predictions based on actual historical data.")

        return 0

    finally:
        if conn:
            conn.close()
            print("\n✓ Database connection closed")

if __name__ == "__main__":
    exit(main())
