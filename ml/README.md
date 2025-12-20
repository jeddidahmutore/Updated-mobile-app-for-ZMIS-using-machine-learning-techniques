# ZMIS Machine Learning Engine

ML models for revenue prediction and fraud detection in mining operations.

## 🎯 Features

### Revenue Prediction
- **Target**: 95% accuracy
- **Input**: Historical production data, market prices
- **Output**: Revenue forecasts (daily/monthly/yearly)

### Fraud Detection
- **Method**: Anomaly detection
- **Triggers**: Price deviations, quantity anomalies, calculation errors
- **Output**: Risk scores (low/medium/high)

## 🔧 Current Implementation

**Basic Models** (v1.0):
- Simple statistical analysis
- Historical averages with trend factors
- Variance-based confidence scoring

## 🚀 Future Enhancements

- [ ] Advanced ML models (Random Forest, XGBoost)
- [ ] Real-time market price integration
- [ ] Seasonal trend analysis
- [ ] Commodity price correlation
- [ ] Advanced fraud detection algorithms

## 📊 Model Performance

Current metrics tracked:
- Mean Absolute Error (MAE)
- Mean Absolute Percentage Error (MAPE)
- Accuracy within 10% threshold
- Confidence scores

## 🧪 Usage

Models are integrated into the Flask API:
```python
# Revenue prediction
POST /api/ml/predict-revenue
{
  "mineral_type": "copper",
  "prediction_period": 30
}

# Fraud detection
POST /api/ml/fraud-detection
{
  "report_id": 123
}
```
