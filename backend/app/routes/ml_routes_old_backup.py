from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt
from config.database import get_db_cursor
import numpy as np
from datetime import datetime, timedelta

ml_bp = Blueprint('ml', __name__)

def require_role(allowed_roles):
    """Decorator to check user role"""
    def decorator(f):
        def wrapper(*args, **kwargs):
            claims = get_jwt()
            user_role = claims.get('role')
            if user_role not in allowed_roles:
                return jsonify({'error': 'Insufficient permissions'}), 403
            return f(*args, **kwargs)
        wrapper.__name__ = f.__name__
        return wrapper
    return decorator

@ml_bp.route('/predict-revenue', methods=['POST'])
@jwt_required()
@require_role(['admin', 'regulator', 'analyst'])
def predict_revenue():
    """Predict mining revenue using ML model"""
    try:
        data = request.get_json()
        mineral_type = data.get('mineral_type')
        prediction_period = data.get('prediction_period', 30)  # days
        
        if not mineral_type:
            return jsonify({'error': 'Mineral type is required'}), 400
        
        with get_db_cursor() as cursor:
            # Get historical production data
            cursor.execute("""
                SELECT report_date, quantity_produced, market_price, total_value
                FROM production_reports
                WHERE mineral_type = %s 
                AND report_date >= %s
                ORDER BY report_date DESC
                LIMIT 100
            """, (mineral_type, datetime.now() - timedelta(days=365)))
            
            historical_data = cursor.fetchall()
            
            if len(historical_data) < 10:
                return jsonify({'error': 'Insufficient historical data for prediction'}), 400
            
            # Simple ML prediction (placeholder - replace with actual ML model)
            quantities = [float(row['quantity_produced']) for row in historical_data]
            prices = [float(row['market_price']) for row in historical_data]
            values = [float(row['total_value']) for row in historical_data]
            
            # Calculate trends
            avg_quantity = np.mean(quantities)
            avg_price = np.mean(prices)
            avg_daily_value = np.mean(values)
            
            # Simple prediction based on historical averages with trend
            recent_avg = np.mean(values[:10])  # Last 10 reports
            trend_factor = recent_avg / np.mean(values[10:20]) if len(values) > 20 else 1.0
            
            predicted_daily_revenue = avg_daily_value * trend_factor
            predicted_total_revenue = predicted_daily_revenue * prediction_period
            
            # Calculate confidence score (simplified)
            variance = np.var(values)
            confidence_score = max(0.5, min(0.95, 1 - (variance / (avg_daily_value ** 2))))
            
            # Store prediction
            prediction_date = datetime.now().date()
            cursor.execute("""
                INSERT INTO revenue_predictions 
                (prediction_date, mineral_type, predicted_revenue, confidence_score, model_version)
                VALUES (%s, %s, %s, %s, %s) RETURNING id
            """, (
                prediction_date,
                mineral_type,
                predicted_total_revenue,
                confidence_score,
                'v1.0-simple'
            ))
            
            prediction_id = cursor.fetchone()['id']
            
            return jsonify({
                'prediction_id': prediction_id,
                'mineral_type': mineral_type,
                'prediction_period_days': prediction_period,
                'predicted_revenue': round(predicted_total_revenue, 2),
                'predicted_daily_revenue': round(predicted_daily_revenue, 2),
                'confidence_score': round(confidence_score, 4),
                'model_version': 'v1.0-simple',
                'prediction_date': prediction_date.isoformat(),
                'historical_data_points': len(historical_data)
            }), 200
            
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@ml_bp.route('/fraud-detection', methods=['POST'])
@jwt_required()
@require_role(['admin', 'regulator', 'analyst'])
def detect_fraud():
    """Detect potential fraud in production reports"""
    try:
        data = request.get_json()
        company_id = data.get('company_id')
        report_id = data.get('report_id')
        
        with get_db_cursor() as cursor:
            if report_id:
                # Analyze specific report
                cursor.execute("""
                    SELECT pr.*, c.name as company_name
                    FROM production_reports pr
                    JOIN mining_companies c ON pr.company_id = c.id
                    WHERE pr.id = %s
                """, (report_id,))
                report = cursor.fetchone()
                
                if not report:
                    return jsonify({'error': 'Report not found'}), 404
                
                # Get historical data for comparison
                cursor.execute("""
                    SELECT quantity_produced, market_price, total_value
                    FROM production_reports
                    WHERE company_id = %s AND mineral_type = %s
                    AND id != %s
                    ORDER BY report_date DESC
                    LIMIT 20
                """, (report['company_id'], report['mineral_type'], report_id))
                
                historical = cursor.fetchall()
                
                if len(historical) < 5:
                    return jsonify({
                        'report_id': report_id,
                        'fraud_risk': 'low',
                        'risk_score': 0.1,
                        'reason': 'Insufficient historical data for comparison'
                    }), 200
                
                # Fraud detection logic
                current_quantity = float(report['quantity_produced'])
                current_price = float(report['market_price'])
                current_value = float(report['total_value'])
                
                hist_quantities = [float(h['quantity_produced']) for h in historical]
                hist_prices = [float(h['market_price']) for h in historical]
                hist_values = [float(h['total_value']) for h in historical]
                
                avg_quantity = np.mean(hist_quantities)
                avg_price = np.mean(hist_prices)
                avg_value = np.mean(hist_values)
                
                # Calculate anomaly scores
                quantity_deviation = abs(current_quantity - avg_quantity) / avg_quantity
                price_deviation = abs(current_price - avg_price) / avg_price
                value_deviation = abs(current_value - avg_value) / avg_value
                
                # Check for calculation errors
                expected_value = current_quantity * current_price
                calculation_error = abs(current_value - expected_value) / expected_value
                
                # Risk scoring
                risk_factors = []
                risk_score = 0.0
                
                if quantity_deviation > 0.5:  # 50% deviation
                    risk_factors.append(f"Quantity deviation: {quantity_deviation:.2%}")
                    risk_score += 0.3
                
                if price_deviation > 0.3:  # 30% deviation
                    risk_factors.append(f"Price deviation: {price_deviation:.2%}")
                    risk_score += 0.2
                
                if calculation_error > 0.01:  # 1% calculation error
                    risk_factors.append(f"Calculation error: {calculation_error:.2%}")
                    risk_score += 0.4
                
                if value_deviation > 0.4:  # 40% value deviation
                    risk_factors.append(f"Value deviation: {value_deviation:.2%}")
                    risk_score += 0.3
                
                # Determine risk level
                if risk_score >= 0.7:
                    fraud_risk = 'high'
                elif risk_score >= 0.4:
                    fraud_risk = 'medium'
                else:
                    fraud_risk = 'low'
                
                return jsonify({
                    'report_id': report_id,
                    'company_name': report['company_name'],
                    'fraud_risk': fraud_risk,
                    'risk_score': round(risk_score, 3),
                    'risk_factors': risk_factors,
                    'analysis': {
                        'current_quantity': current_quantity,
                        'avg_historical_quantity': round(avg_quantity, 2),
                        'current_price': current_price,
                        'avg_historical_price': round(avg_price, 2),
                        'current_value': current_value,
                        'expected_value': round(expected_value, 2)
                    }
                }), 200
                
            else:
                return jsonify({'error': 'Report ID is required'}), 400
                
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@ml_bp.route('/predictions', methods=['GET'])
@jwt_required()
def get_predictions():
    """Get historical predictions"""
    try:
        mineral_type = request.args.get('mineral_type')
        limit = int(request.args.get('limit', 50))
        
        with get_db_cursor() as cursor:
            query = """
                SELECT id, prediction_date, mineral_type, predicted_revenue,
                       confidence_score, model_version, actual_revenue, created_at
                FROM revenue_predictions
            """
            params = []
            
            if mineral_type:
                query += " WHERE mineral_type = %s"
                params.append(mineral_type)
            
            query += " ORDER BY prediction_date DESC LIMIT %s"
            params.append(limit)
            
            cursor.execute(query, params)
            predictions = cursor.fetchall()
            
            return jsonify({
                'predictions': [dict(pred) for pred in predictions]
            }), 200
            
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@ml_bp.route('/model-performance', methods=['GET'])
@jwt_required()
@require_role(['admin', 'analyst'])
def get_model_performance():
    """Get ML model performance metrics"""
    try:
        with get_db_cursor() as cursor:
            # Get predictions with actual values
            cursor.execute("""
                SELECT predicted_revenue, actual_revenue, confidence_score
                FROM revenue_predictions
                WHERE actual_revenue IS NOT NULL
                ORDER BY prediction_date DESC
                LIMIT 100
            """)
            
            results = cursor.fetchall()
            
            if not results:
                return jsonify({
                    'message': 'No performance data available yet',
                    'total_predictions': 0
                }), 200
            
            # Calculate performance metrics
            predicted = [float(r['predicted_revenue']) for r in results]
            actual = [float(r['actual_revenue']) for r in results]
            
            # Mean Absolute Error
            mae = np.mean([abs(p - a) for p, a in zip(predicted, actual)])
            
            # Mean Absolute Percentage Error
            mape = np.mean([abs((a - p) / a) for p, a in zip(predicted, actual) if a != 0])
            
            # Accuracy (within 10% threshold)
            accuracy = sum([1 for p, a in zip(predicted, actual) 
                           if abs(p - a) / a <= 0.1]) / len(results)
            
            return jsonify({
                'total_predictions': len(results),
                'mae': round(mae, 2),
                'mape': round(mape * 100, 2),  # Convert to percentage
                'accuracy_10_percent': round(accuracy * 100, 2),  # Convert to percentage
                'avg_confidence': round(np.mean([float(r['confidence_score']) for r in results]), 4)
            }), 200
            
    except Exception as e:
        return jsonify({'error': str(e)}), 500
