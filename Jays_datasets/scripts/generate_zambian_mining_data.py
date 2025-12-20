"""
Zambian Mining Dataset Generator
Generates realistic synthetic mining production and revenue data for Zambia
Based on real statistics: Copper (763,287 MT in 2022), Cobalt (2,900 MT in 2017)
"""

import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import random

# Set random seed for reproducibility
np.random.seed(42)
random.seed(42)

class ZambianMiningDataGenerator:
    """Generate realistic Zambian mining production data"""

    def __init__(self):
        # Major minerals in Zambia with realistic production ranges
        self.minerals = {
            'Copper': {
                'annual_production': 763287,  # MT (2022 actual)
                'price_range': (7000, 10000),  # USD per MT
                'price_volatility': 0.15,
                'seasonal_variation': 0.08,
                'royalty_rate': 0.055  # 5.5% for copper
            },
            'Cobalt': {
                'annual_production': 2900,  # MT (2017 actual)
                'price_range': (30000, 55000),  # USD per MT
                'price_volatility': 0.25,
                'seasonal_variation': 0.12,
                'royalty_rate': 0.08  # 8% for cobalt
            },
            'Emerald': {
                'annual_production': 50,  # MT
                'price_range': (50000, 150000),  # USD per MT
                'price_volatility': 0.30,
                'seasonal_variation': 0.15,
                'royalty_rate': 0.06
            },
            'Gold': {
                'annual_production': 2.5,  # MT
                'price_range': (55000000, 65000000),  # USD per MT
                'price_volatility': 0.12,
                'seasonal_variation': 0.05,
                'royalty_rate': 0.06
            },
            'Manganese': {
                'annual_production': 15000,  # MT
                'price_range': (150, 400),  # USD per MT
                'price_volatility': 0.18,
                'seasonal_variation': 0.10,
                'royalty_rate': 0.05
            }
        }

        # Major mining companies in Zambia
        self.companies = [
            'Konkola Copper Mines',
            'First Quantum Minerals',
            'Mopani Copper Mines',
            'Kansanshi Mining',
            'Barrick Lumwana',
            'ZCCM Investments Holdings',
            'Chibuluma Mines',
            'Chambishi Copper Smelter',
            'Kagem Mining',
            'Gemfields Zambia'
        ]

        # License types
        self.license_types = [
            'Large Scale Mining License',
            'Small Scale Mining License',
            'Gemstone Mining License',
            'Exploration License'
        ]

    def generate_market_price(self, mineral, date, base_trend=0.02):
        """Generate realistic market price with trends and seasonality"""
        config = self.minerals[mineral]
        base_price = np.mean(config['price_range'])

        # Add long-term trend
        days_from_start = (date - datetime(2020, 1, 1)).days
        trend = base_price * base_trend * (days_from_start / 365)

        # Add seasonal variation
        seasonal = base_price * config['seasonal_variation'] * np.sin(2 * np.pi * date.timetuple().tm_yday / 365)

        # Add random volatility
        volatility = np.random.normal(0, base_price * config['price_volatility'])

        price = base_price + trend + seasonal + volatility
        return max(config['price_range'][0], min(config['price_range'][1], price))

    def generate_production_quantity(self, mineral, date, company_scale=1.0):
        """Generate realistic production quantity"""
        config = self.minerals[mineral]
        daily_production = (config['annual_production'] / 365) * company_scale

        # Add variability (operational efficiency, maintenance, etc.)
        variation = np.random.normal(1.0, 0.15)
        variation = max(0.5, min(1.5, variation))  # Clamp between 50% and 150%

        return daily_production * variation

    def generate_fraud_patterns(self, data, fraud_percentage=0.05):
        """Inject realistic fraud patterns into the data"""
        n_frauds = int(len(data) * fraud_percentage)
        fraud_indices = np.random.choice(len(data), n_frauds, replace=False)

        for idx in fraud_indices:
            fraud_type = np.random.choice([
                'underreporting_quantity',
                'underreporting_price',
                'underreporting_both',
                'duplicate_reporting',
                'delayed_reporting'
            ])

            if fraud_type == 'underreporting_quantity':
                data.loc[idx, 'quantity_produced'] *= np.random.uniform(0.5, 0.8)
                data.loc[idx, 'is_fraudulent'] = 1
                data.loc[idx, 'fraud_type'] = 'quantity_underreport'

            elif fraud_type == 'underreporting_price':
                data.loc[idx, 'market_price'] *= np.random.uniform(0.6, 0.85)
                data.loc[idx, 'is_fraudulent'] = 1
                data.loc[idx, 'fraud_type'] = 'price_underreport'

            elif fraud_type == 'underreporting_both':
                data.loc[idx, 'quantity_produced'] *= np.random.uniform(0.6, 0.85)
                data.loc[idx, 'market_price'] *= np.random.uniform(0.7, 0.9)
                data.loc[idx, 'is_fraudulent'] = 1
                data.loc[idx, 'fraud_type'] = 'combined_underreport'

            # Recalculate totals
            data.loc[idx, 'total_value'] = data.loc[idx, 'quantity_produced'] * data.loc[idx, 'market_price']
            data.loc[idx, 'royalty_due'] = data.loc[idx, 'total_value'] * data.loc[idx, 'royalty_rate']

        return data

    def generate_dataset(self, start_date='2020-01-01', end_date='2025-11-12',
                        include_fraud=True, fraud_rate=0.05):
        """Generate complete mining dataset"""
        start = datetime.strptime(start_date, '%Y-%m-%d')
        end = datetime.strptime(end_date, '%Y-%m-%d')

        records = []
        current_date = start

        print(f"Generating dataset from {start_date} to {end_date}...")

        while current_date <= end:
            # Each company reports monthly
            if current_date.day == 1:
                for company in self.companies:
                    # Each company mines 1-3 minerals
                    company_minerals = np.random.choice(
                        list(self.minerals.keys()),
                        size=np.random.randint(1, 4),
                        replace=False
                    )

                    for mineral in company_minerals:
                        # Company scale factor (some companies are larger)
                        scale = np.random.uniform(0.05, 0.25)

                        quantity = self.generate_production_quantity(mineral, current_date, scale)
                        price = self.generate_market_price(mineral, current_date)
                        total_value = quantity * price

                        royalty_rate = self.minerals[mineral]['royalty_rate']
                        royalty_due = total_value * royalty_rate

                        # Payment compliance (90% pay on time)
                        payment_compliance = np.random.random()
                        royalty_paid = royalty_due if payment_compliance > 0.1 else royalty_due * np.random.uniform(0.5, 0.95)

                        record = {
                            'report_date': current_date.strftime('%Y-%m-%d'),
                            'company_name': company,
                            'license_type': np.random.choice(self.license_types),
                            'mineral_type': mineral,
                            'quantity_produced': round(quantity, 2),
                            'unit': 'MT',  # Metric Tons
                            'market_price': round(price, 2),
                            'total_value': round(total_value, 2),
                            'royalty_rate': royalty_rate,
                            'royalty_due': round(royalty_due, 2),
                            'royalty_paid': round(royalty_paid, 2),
                            'payment_status': 'paid' if payment_compliance > 0.1 else 'partial',
                            'is_fraudulent': 0,
                            'fraud_type': 'none'
                        }
                        records.append(record)

            current_date += timedelta(days=1)

        df = pd.DataFrame(records)
        print(f"Generated {len(df)} production records")

        # Add fraud patterns
        if include_fraud:
            print(f"Injecting fraud patterns ({fraud_rate*100}% fraud rate)...")
            df = self.generate_fraud_patterns(df, fraud_rate)
            print(f"Fraudulent records: {df['is_fraudulent'].sum()} ({df['is_fraudulent'].sum()/len(df)*100:.2f}%)")

        return df

    def add_features_for_ml(self, df):
        """Add engineered features for ML models"""
        df = df.copy()
        df['report_date'] = pd.to_datetime(df['report_date'])

        # Time-based features
        df['year'] = df['report_date'].dt.year
        df['month'] = df['report_date'].dt.month
        df['quarter'] = df['report_date'].dt.quarter
        df['day_of_year'] = df['report_date'].dt.dayofyear

        # Price deviation from mineral average
        df['price_deviation'] = df.groupby('mineral_type')['market_price'].transform(
            lambda x: (x - x.mean()) / x.std()
        )

        # Quantity deviation from company-mineral average
        df['quantity_deviation'] = df.groupby(['company_name', 'mineral_type'])['quantity_produced'].transform(
            lambda x: (x - x.mean()) / x.std()
        )

        # Revenue features
        df['revenue_deviation'] = df.groupby(['company_name', 'mineral_type'])['total_value'].transform(
            lambda x: (x - x.mean()) / x.std()
        )

        # Payment compliance rate
        df['payment_compliance_rate'] = df['royalty_paid'] / df['royalty_due']

        # Rolling averages (3-month)
        df = df.sort_values(['company_name', 'mineral_type', 'report_date'])
        df['rolling_avg_quantity'] = df.groupby(['company_name', 'mineral_type'])['quantity_produced'].transform(
            lambda x: x.rolling(window=3, min_periods=1).mean()
        )
        df['rolling_avg_revenue'] = df.groupby(['company_name', 'mineral_type'])['total_value'].transform(
            lambda x: x.rolling(window=3, min_periods=1).mean()
        )

        return df


def main():
    """Generate datasets and save to TYPO drive"""
    generator = ZambianMiningDataGenerator()

    # Generate main dataset (2020-2025)
    print("\n" + "="*60)
    print("GENERATING ZAMBIAN MINING PRODUCTION DATASET")
    print("="*60 + "\n")

    df = generator.generate_dataset(
        start_date='2020-01-01',
        end_date='2025-11-12',
        include_fraud=True,
        fraud_rate=0.05
    )

    # Add ML features
    print("\nAdding ML features...")
    df_ml = generator.add_features_for_ml(df)

    # Save datasets
    output_dir = '/media/kaps100/TYPO 1/Jays_datasets/raw_data'

    print(f"\nSaving datasets to {output_dir}...")
    df.to_csv(f'{output_dir}/zambian_mining_production_2020_2025.csv', index=False)
    df_ml.to_csv(f'{output_dir}/zambian_mining_production_ml_features.csv', index=False)

    # Generate summary statistics
    print("\n" + "="*60)
    print("DATASET SUMMARY")
    print("="*60)
    print(f"\nTotal records: {len(df):,}")
    print(f"Date range: {df['report_date'].min()} to {df['report_date'].max()}")
    print(f"Companies: {df['company_name'].nunique()}")
    print(f"Minerals: {', '.join(df['mineral_type'].unique())}")
    print(f"\nFraudulent records: {df['is_fraudulent'].sum():,} ({df['is_fraudulent'].sum()/len(df)*100:.2f}%)")

    print("\n--- Production by Mineral ---")
    production_summary = df.groupby('mineral_type').agg({
        'quantity_produced': 'sum',
        'total_value': 'sum'
    }).round(2)
    print(production_summary)

    print("\n--- Top 5 Companies by Revenue ---")
    company_revenue = df.groupby('company_name')['total_value'].sum().sort_values(ascending=False).head()
    print(company_revenue)

    print("\n✓ Datasets saved successfully!")
    print(f"  - {output_dir}/zambian_mining_production_2020_2025.csv")
    print(f"  - {output_dir}/zambian_mining_production_ml_features.csv")


if __name__ == "__main__":
    main()
