"""
Retrain ML models for ZMIS with current environment
This creates models compatible with your installed numpy/scikit-learn versions
"""

import pickle
import numpy as np
import pandas as pd
from sklearn.ensemble import GradientBoostingRegressor, RandomForestClassifier
from sklearn.preprocessing import StandardScaler, LabelEncoder
from sklearn.model_selection import train_test_split
import os
from datetime import datetime, timedelta
import random

def generate_synthetic_mining_data(n_samples=10000):
    """Generate realistic synthetic mining data for training"""

    companies = [
        'Kansanshi Mining', 'Mopani Copper Mines', 'Konkola Copper Mines',
        'Lumwana Mining', 'Sentinel Copper Mine', 'Chambishi Metals',
        'NFC Africa Mining', 'Chibuluma Mines', 'Kalumbila Minerals'
    ]

    minerals = ['Copper', 'Cobalt', 'Gold', 'Emerald', 'Manganese']

    mineral_prices = {
        'Copper': (7500, 9500),
        'Cobalt': (30000, 45000),
        'Gold': (55000, 65000),
        'Emerald': (2000, 5000),
        'Manganese': (1500, 2500)
    }

    royalty_rates = {
        'Copper': 0.055,
        'Cobalt': 0.08,
        'Gold': 0.05,
        'Emerald': 0.06,
        'Manganese': 0.05
    }

    data = []

    for _ in range(n_samples):
        company = random.choice(companies)
        mineral = random.choice(minerals)

        # Production quantity (MT)
        quantity = random.uniform(50, 500)

        # Market price
        price_range = mineral_prices[mineral]
        price = random.uniform(price_range[0], price_range[1])

        # Calculate revenue with some variance
        efficiency = random.uniform(0.80, 0.98)
        base_revenue = quantity * price * efficiency

        # Add some noise
        noise = random.uniform(-0.05, 0.05)
        actual_revenue = base_revenue * (1 + noise)

        # Royalty calculation
        royalty_rate = royalty_rates[mineral]
        expected_royalty = actual_revenue * royalty_rate

        # Some reports have underpayment (potential fraud)
        is_fraud = random.random() < 0.05  # 5% fraud rate
        if is_fraud:
            payment_ratio = random.uniform(0.60, 0.85)
        else:
            payment_ratio = random.uniform(0.95, 1.02)

        actual_royalty = expected_royalty * payment_ratio

        # Time features
        date = datetime.now() - timedelta(days=random.randint(0, 3650))

        data.append({
            'company_name': company,
            'mineral_type': mineral,
            'quantity_produced': quantity,
            'market_price': price,
            'revenue': actual_revenue,
            'expected_royalty': expected_royalty,
            'actual_royalty': actual_royalty,
            'is_fraud': int(is_fraud),
            'year': date.year,
            'month': date.month,
            'quarter': (date.month - 1) // 3 + 1
        })

    return pd.DataFrame(data)

def train_revenue_model(df):
    """Train revenue prediction model"""
    print("Training Revenue Prediction Model...")

    # Encode categorical variables
    company_encoder = LabelEncoder()
    mineral_encoder = LabelEncoder()

    df['company_encoded'] = company_encoder.fit_transform(df['company_name'])
    df['mineral_encoded'] = mineral_encoder.fit_transform(df['mineral_type'])

    # Features for revenue prediction
    X = df[['company_encoded', 'mineral_encoded', 'quantity_produced',
            'market_price', 'year', 'month', 'quarter']].values
    y = df['revenue'].values

    # Split data
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

    # Scale features
    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)

    # Train model
    model = GradientBoostingRegressor(
        n_estimators=100,
        learning_rate=0.1,
        max_depth=5,
        random_state=42
    )
    model.fit(X_train_scaled, y_train)

    # Evaluate
    train_score = model.score(X_train_scaled, y_train)
    test_score = model.score(X_test_scaled, y_test)

    print(f"  Train R² Score: {train_score:.6f}")
    print(f"  Test R² Score: {test_score:.6f}")

    return model, scaler, company_encoder, mineral_encoder

def train_fraud_model(df):
    """Train fraud detection model"""
    print("Training Fraud Detection Model...")

    # Calculate fraud indicators
    df['royalty_ratio'] = df['actual_royalty'] / df['expected_royalty']
    df['value_per_ton'] = df['revenue'] / df['quantity_produced']

    # Encode
    company_encoder = LabelEncoder()
    mineral_encoder = LabelEncoder()

    df['company_encoded'] = company_encoder.fit_transform(df['company_name'])
    df['mineral_encoded'] = mineral_encoder.fit_transform(df['mineral_type'])

    # Features for fraud detection
    X = df[['company_encoded', 'mineral_encoded', 'quantity_produced',
            'market_price', 'revenue', 'expected_royalty', 'actual_royalty',
            'royalty_ratio', 'value_per_ton']].values
    y = df['is_fraud'].values

    # Split data
    X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

    # Scale features
    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)
    X_test_scaled = scaler.transform(X_test)

    # Train model
    model = RandomForestClassifier(
        n_estimators=100,
        max_depth=10,
        random_state=42,
        class_weight='balanced'  # Handle imbalanced data
    )
    model.fit(X_train_scaled, y_train)

    # Evaluate
    train_score = model.score(X_train_scaled, y_train)
    test_score = model.score(X_test_scaled, y_test)

    from sklearn.metrics import precision_score, recall_score
    y_pred = model.predict(X_test_scaled)
    precision = precision_score(y_test, y_pred, zero_division=0)
    recall = recall_score(y_test, y_pred, zero_division=0)

    print(f"  Train Accuracy: {train_score:.6f}")
    print(f"  Test Accuracy: {test_score:.6f}")
    print(f"  Precision: {precision:.6f}")
    print(f"  Recall: {recall:.6f}")

    return model, scaler

def main():
    print("=" * 50)
    print("ZMIS Model Retraining Script")
    print("=" * 50)

    # Create models directory if it doesn't exist
    models_dir = 'ml_models'
    if not os.path.exists(models_dir):
        os.makedirs(models_dir)

    # Generate training data
    print("\n1. Generating synthetic training data...")
    df = generate_synthetic_mining_data(n_samples=10000)
    print(f"   Generated {len(df)} training samples")

    # Train revenue model
    print("\n2. Training Revenue Prediction Model...")
    revenue_model, revenue_scaler, company_encoder, mineral_encoder = train_revenue_model(df)

    # Save revenue model
    with open(f'{models_dir}/gradient_boosting_revenue_mega.pkl', 'wb') as f:
        pickle.dump(revenue_model, f)
    print("   Saved: gradient_boosting_revenue_mega.pkl")

    with open(f'{models_dir}/revenue_scaler_mega.pkl', 'wb') as f:
        pickle.dump(revenue_scaler, f)
    print("   Saved: revenue_scaler_mega.pkl")

    # Train fraud model
    print("\n3. Training Fraud Detection Model...")
    fraud_model, fraud_scaler = train_fraud_model(df)

    # Save fraud model
    with open(f'{models_dir}/random_forest_fraud_mega.pkl', 'wb') as f:
        pickle.dump(fraud_model, f)
    print("   Saved: random_forest_fraud_mega.pkl")

    with open(f'{models_dir}/fraud_scaler_mega.pkl', 'wb') as f:
        pickle.dump(fraud_scaler, f)
    print("   Saved: fraud_scaler_mega.pkl")

    # Save encoders
    encoders = {
        'company': company_encoder,
        'mineral': mineral_encoder
    }
    with open(f'{models_dir}/encoders_mega.pkl', 'wb') as f:
        pickle.dump(encoders, f)
    print("   Saved: encoders_mega.pkl")

    print("\n" + "=" * 50)
    print("SUCCESS! All models retrained and saved.")
    print("Models are now compatible with your environment:")
    print(f"  - NumPy: {np.__version__}")
    import sklearn
    print(f"  - scikit-learn: {sklearn.__version__}")
    print("=" * 50)
    print("\nRESTART your Flask server to use the new models!")

if __name__ == "__main__":
    main()
