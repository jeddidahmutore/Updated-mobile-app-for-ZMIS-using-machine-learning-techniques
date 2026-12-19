"""
Seed the database with SAMPLE data for demos and screenshots.

Every company, licence, report and user created here is invented.
The company names are fictional and the figures are generated.

Usage (from the backend folder):
    DEMO_PASSWORD=YourDemoPassword python seed_demo.py

Creates four demo accounts, one per role:
    demo.admin@zmis.test, demo.regulator@zmis.test,
    demo.analyst@zmis.test, demo.inspector@zmis.test
all with the password in DEMO_PASSWORD (default: DemoPass123).
"""

import os
import random
from datetime import date, timedelta

from werkzeug.security import generate_password_hash

from config.database import get_db_cursor, init_db

random.seed(2025)

PASSWORD = os.getenv("DEMO_PASSWORD", "DemoPass123")

USERS = [
    ("demo_admin", "demo.admin@zmis.test", "admin"),
    ("demo_regulator", "demo.regulator@zmis.test", "regulator"),
    ("demo_analyst", "demo.analyst@zmis.test", "analyst"),
    ("demo_inspector", "demo.inspector@zmis.test", "inspector"),
]

# Fictional companies (sample data only)
COMPANIES = [
    ("Copperbelt Ridge Mining Ltd", "SAMPLE-CRM-001", "Chingola, Copperbelt Province", "Copper"),
    ("Kafue Valley Minerals", "SAMPLE-KVM-002", "Kafue, Lusaka Province", "Copper"),
    ("Solwezi Cobalt Ltd", "SAMPLE-SCL-003", "Solwezi, North Western Province", "Cobalt"),
    ("Luapula Gold Resources", "SAMPLE-LGR-004", "Mansa, Luapula Province", "Gold"),
    ("Ndola Emerald Works", "SAMPLE-NEW-005", "Ndola, Copperbelt Province", "Emerald"),
    ("Serenje Manganese Company", "SAMPLE-SMC-006", "Serenje, Central Province", "Manganese"),
    ("Kitwe Smelting PLC", "SAMPLE-KSP-007", "Kitwe, Copperbelt Province", "Copper"),
    ("Mwinilunga Cobalt Holdings", "SAMPLE-MCH-008", "Mwinilunga, North Western Province", "Cobalt"),
]

PRICES = {
    "Copper": (8200, 9600),
    "Cobalt": (31000, 42000),
    "Gold": (58000, 66000),
    "Emerald": (2500, 4800),
    "Manganese": (1600, 2400),
}
QUANTITY = {
    "Copper": (1200, 4200),
    "Cobalt": (60, 260),
    "Gold": (0.4, 2.5),
    "Emerald": (5, 40),
    "Manganese": (800, 3000),
}
ROYALTY = {"Copper": 0.055, "Cobalt": 0.08, "Gold": 0.05, "Emerald": 0.06, "Manganese": 0.05}


def seed():
    init_db()
    with get_db_cursor() as cur:
        user_ids = {}
        for username, email, role in USERS:
            cur.execute(
                """
                INSERT INTO users (username, email, password_hash, role)
                VALUES (%s, %s, %s, %s)
                ON CONFLICT (email) DO UPDATE SET password_hash = EXCLUDED.password_hash, role = EXCLUDED.role
                RETURNING id
                """,
                (username, email, generate_password_hash(PASSWORD), role),
            )
            user_ids[role] = cur.fetchone()["id"]

        company_ids = []
        for i, (name, reg, address, mineral) in enumerate(COMPANIES):
            slug = reg.split("-")[1].lower()
            cur.execute(
                """
                INSERT INTO mining_companies (name, registration_number, contact_email, contact_phone, address, status)
                VALUES (%s, %s, %s, %s, %s, %s)
                ON CONFLICT (registration_number) DO UPDATE SET name = EXCLUDED.name
                RETURNING id
                """,
                (name, reg, f"info@{slug}.example", f"+260 97 000 00{i:02d}", address,
                 "suspended" if i == 5 else "active"),
            )
            cid = cur.fetchone()["id"]
            company_ids.append((cid, mineral))
            cur.execute(
                """
                INSERT INTO mining_licenses (license_number, company_id, license_type, mineral_type,
                                             issue_date, expiry_date, status, location)
                VALUES (%s, %s, %s, %s, %s, %s, 'active', %s)
                ON CONFLICT (license_number) DO NOTHING
                """,
                (f"SAMPLE-LML-{i + 1:03d}", cid, "Large scale mining licence", mineral,
                 date(2019 + i % 4, 3, 1), date(2034 + i % 4, 2, 28), address),
            )

        cur.execute("SELECT COUNT(*) AS n FROM production_reports")
        if cur.fetchone()["n"] == 0:
            today = date.today().replace(day=1)
            for months_back in range(12, -1, -1):
                month = (today - timedelta(days=30 * months_back)).replace(day=28)
                for cid, mineral in company_ids:
                    if random.random() < 0.25:
                        continue
                    qty = round(random.uniform(*QUANTITY[mineral]), 2)
                    price = round(random.uniform(*PRICES[mineral]), 2)
                    value = round(qty * price, 2)
                    due = round(value * ROYALTY[mineral], 2)
                    # About one report in five underpays its royalty, for the fraud checks
                    paid = round(due * random.uniform(0.55, 0.9), 2) if random.random() < 0.2 else due
                    if months_back == 0:
                        status = "pending"
                    else:
                        status = random.choices(["approved", "pending", "rejected"], [0.75, 0.15, 0.10])[0]
                    cur.execute(
                        """
                        INSERT INTO production_reports
                            (company_id, report_date, mineral_type, quantity_produced, unit, market_price,
                             total_value, royalty_due, royalty_paid, status, submitted_by)
                        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                        """,
                        (cid, month, mineral, qty, "kg" if mineral == "Gold" else "MT", price,
                         value, due, paid, status, user_ids["inspector"]),
                    )
    print("Sample data ready. Demo users:", ", ".join(email for _, email, _ in USERS))


if __name__ == "__main__":
    seed()
