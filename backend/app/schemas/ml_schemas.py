"""
Machine Learning prediction and analytics schemas
"""
from typing import Optional, List
from pydantic import BaseModel, Field, field_validator
from datetime import datetime, date


class RevenuePredictionRequestSchema(BaseModel):
    """Revenue prediction request schema"""
    mineral_type: str = Field(..., description="Type of mineral to predict revenue for")
    prediction_period: int = Field(default=30, description="Number of days to predict", ge=1, le=365)

    @field_validator('mineral_type')
    @classmethod
    def validate_mineral_type(cls, v):
        """Validate mineral type"""
        allowed_minerals = ['copper', 'cobalt', 'gold', 'emerald', 'manganese', 'zinc']
        v_lower = v.lower()
        if v_lower not in allowed_minerals:
            raise ValueError(f'Mineral type must be one of: {", ".join(allowed_minerals)}')
        return v_lower

    class Config:
        json_schema_extra = {
            "example": {
                "mineral_type": "copper",
                "prediction_period": 30
            }
        }


class TrendAnalysis(BaseModel):
    """Trend analysis sub-schema"""
    direction: str = Field(..., description="Trend direction: increasing, decreasing, or stable")
    strength: str = Field(..., description="Trend strength: strong, moderate, or weak")
    volatility: str = Field(..., description="Price volatility: high, medium, or low")

    class Config:
        json_schema_extra = {
            "example": {
                "direction": "increasing",
                "strength": "moderate",
                "volatility": "low"
            }
        }


class RevenuePredictionResponseSchema(BaseModel):
    """Revenue prediction response schema"""
    mineral_type: str = Field(..., description="Mineral type")
    prediction_period_days: int = Field(..., description="Prediction period in days")
    predicted_revenue: float = Field(..., description="Predicted revenue in USD")
    confidence_score: float = Field(..., description="Prediction confidence (0-1)", ge=0, le=1)
    trend_analysis: TrendAnalysis = Field(..., description="Trend analysis")
    historical_avg_revenue: float = Field(..., description="Historical average revenue")
    prediction_date: datetime = Field(..., description="When the prediction was made")
    model_version: str = Field(..., description="ML model version used")

    class Config:
        json_schema_extra = {
            "example": {
                "mineral_type": "copper",
                "prediction_period_days": 30,
                "predicted_revenue": 45000000.00,
                "confidence_score": 0.87,
                "trend_analysis": {
                    "direction": "increasing",
                    "strength": "moderate",
                    "volatility": "low"
                },
                "historical_avg_revenue": 42000000.00,
                "prediction_date": "2025-01-15T10:30:00Z",
                "model_version": "v1.0"
            }
        }


class FraudDetectionRequestSchema(BaseModel):
    """Fraud detection request schema"""
    report_id: int = Field(..., description="Production report ID to analyze", ge=1)

    class Config:
        json_schema_extra = {
            "example": {
                "report_id": 123
            }
        }


class AnomalyDetail(BaseModel):
    """Anomaly detail sub-schema"""
    field: str = Field(..., description="Field name with anomaly")
    expected_range: str = Field(..., description="Expected value range")
    actual_value: float = Field(..., description="Actual value reported")
    deviation_percentage: float = Field(..., description="Deviation from expected (%)")

    class Config:
        json_schema_extra = {
            "example": {
                "field": "quantity_produced",
                "expected_range": "4000-6000 tonnes",
                "actual_value": 15000.0,
                "deviation_percentage": 150.0
            }
        }


class FraudDetectionResponseSchema(BaseModel):
    """Fraud detection response schema"""
    report_id: int = Field(..., description="Analyzed report ID")
    is_anomalous: bool = Field(..., description="Whether anomalies were detected")
    risk_level: str = Field(..., description="Risk level: Low, Medium, or High")
    risk_score: float = Field(..., description="Risk score (0-100)", ge=0, le=100)
    anomalies_detected: List[AnomalyDetail] = Field(..., description="List of detected anomalies")
    recommendation: str = Field(..., description="Recommended action")
    analyzed_at: datetime = Field(..., description="Analysis timestamp")

    class Config:
        json_schema_extra = {
            "example": {
                "report_id": 123,
                "is_anomalous": True,
                "risk_level": "High",
                "risk_score": 85.5,
                "anomalies_detected": [
                    {
                        "field": "quantity_produced",
                        "expected_range": "4000-6000 tonnes",
                        "actual_value": 15000.0,
                        "deviation_percentage": 150.0
                    }
                ],
                "recommendation": "Manual review required - significant deviation from historical patterns",
                "analyzed_at": "2025-01-15T10:30:00Z"
            }
        }


class PredictionHistorySchema(BaseModel):
    """Historical prediction schema"""
    id: int = Field(..., description="Prediction ID")
    prediction_date: datetime = Field(..., description="When prediction was made")
    mineral_type: str = Field(..., description="Mineral type")
    predicted_revenue: float = Field(..., description="Predicted revenue")
    actual_revenue: Optional[float] = Field(None, description="Actual revenue (if available)")
    confidence_score: float = Field(..., description="Confidence score")
    accuracy: Optional[float] = Field(None, description="Prediction accuracy if actual is known")

    class Config:
        from_attributes = True
        json_schema_extra = {
            "example": {
                "id": 1,
                "prediction_date": "2025-01-01T10:00:00Z",
                "mineral_type": "copper",
                "predicted_revenue": 42000000.00,
                "actual_revenue": 43500000.00,
                "confidence_score": 0.85,
                "accuracy": 96.43
            }
        }


class ModelPerformanceSchema(BaseModel):
    """ML model performance metrics schema"""
    model_version: str = Field(..., description="Model version")
    total_predictions: int = Field(..., description="Total predictions made", ge=0)
    predictions_with_actuals: int = Field(..., description="Predictions with actual values", ge=0)
    mean_absolute_error: Optional[float] = Field(None, description="Mean Absolute Error")
    mean_absolute_percentage_error: Optional[float] = Field(None, description="MAPE (%)")
    accuracy_within_10_percent: Optional[float] = Field(None, description="Accuracy within 10% threshold")
    average_confidence_score: float = Field(..., description="Average confidence score", ge=0, le=1)
    last_updated: datetime = Field(..., description="Last metrics update timestamp")

    class Config:
        json_schema_extra = {
            "example": {
                "model_version": "v1.0",
                "total_predictions": 156,
                "predictions_with_actuals": 89,
                "mean_absolute_error": 2150000.00,
                "mean_absolute_percentage_error": 5.2,
                "accuracy_within_10_percent": 87.5,
                "average_confidence_score": 0.83,
                "last_updated": "2025-01-15T10:30:00Z"
            }
        }
