"""
Analytics Routes
Dashboard statistics and analytics endpoints
"""

from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt
from config.database import get_db_cursor
from datetime import datetime, timedelta
import calendar

analytics_bp = Blueprint('analytics', __name__)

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

@analytics_bp.route('/dashboard-stats', methods=['GET'])
@jwt_required()
def get_dashboard_stats():
    """Get comprehensive dashboard statistics"""
    try:
        with get_db_cursor() as cursor:
            stats = {}

            # Total companies
            cursor.execute("SELECT COUNT(*) as count FROM mining_companies")
            stats['total_companies'] = cursor.fetchone()['count']

            # Active companies
            cursor.execute("SELECT COUNT(*) as count FROM mining_companies WHERE status = 'active'")
            stats['active_companies'] = cursor.fetchone()['count']

            # Total production reports
            cursor.execute("SELECT COUNT(*) as count FROM production_reports")
            stats['total_reports'] = cursor.fetchone()['count']

            # Pending reports
            cursor.execute("SELECT COUNT(*) as count FROM production_reports WHERE status = 'pending'")
            stats['pending_reports'] = cursor.fetchone()['count']

            # Approved reports
            cursor.execute("SELECT COUNT(*) as count FROM production_reports WHERE status = 'approved'")
            stats['approved_reports'] = cursor.fetchone()['count']

            # Total revenue (sum of all reports)
            cursor.execute("SELECT COALESCE(SUM(total_value), 0) as total FROM production_reports")
            stats['total_revenue'] = float(cursor.fetchone()['total'])

            # Total royalties due
            cursor.execute("SELECT COALESCE(SUM(royalty_due), 0) as total FROM production_reports")
            stats['total_royalties_due'] = float(cursor.fetchone()['total'])

            # Total royalties paid
            cursor.execute("SELECT COALESCE(SUM(royalty_paid), 0) as total FROM production_reports")
            stats['total_royalties_paid'] = float(cursor.fetchone()['total'])

            # Total users
            cursor.execute("SELECT COUNT(*) as count FROM users")
            stats['total_users'] = cursor.fetchone()['count']

            # ML Predictions count
            cursor.execute("SELECT COUNT(*) as count FROM revenue_predictions")
            stats['ml_predictions'] = cursor.fetchone()['count']

            # Reports this month
            first_day_of_month = datetime.now().replace(day=1).date()
            cursor.execute("""
                SELECT COUNT(*) as count FROM production_reports
                WHERE report_date >= %s
            """, (first_day_of_month,))
            stats['reports_this_month'] = cursor.fetchone()['count']

            # Revenue this month
            cursor.execute("""
                SELECT COALESCE(SUM(total_value), 0) as total FROM production_reports
                WHERE report_date >= %s
            """, (first_day_of_month,))
            stats['revenue_this_month'] = float(cursor.fetchone()['total'])

            return jsonify({
                'success': True,
                'stats': stats,
                'timestamp': datetime.now().isoformat()
            }), 200

    except Exception as e:
        return jsonify({'error': str(e)}), 500

@analytics_bp.route('/mineral-breakdown', methods=['GET'])
@jwt_required()
def get_mineral_breakdown():
    """Get production breakdown by mineral type"""
    try:
        with get_db_cursor() as cursor:
            cursor.execute("""
                SELECT
                    mineral_type,
                    COUNT(*) as report_count,
                    COALESCE(SUM(quantity_produced), 0) as total_quantity,
                    COALESCE(SUM(total_value), 0) as total_value,
                    COALESCE(AVG(market_price), 0) as avg_price
                FROM production_reports
                GROUP BY mineral_type
                ORDER BY total_value DESC
            """)

            breakdown = []
            for row in cursor.fetchall():
                breakdown.append({
                    'mineral_type': row['mineral_type'],
                    'report_count': row['report_count'],
                    'total_quantity': float(row['total_quantity']),
                    'total_value': float(row['total_value']),
                    'avg_price': float(row['avg_price'])
                })

            return jsonify({
                'success': True,
                'breakdown': breakdown
            }), 200

    except Exception as e:
        return jsonify({'error': str(e)}), 500

@analytics_bp.route('/monthly-trends', methods=['GET'])
@jwt_required()
def get_monthly_trends():
    """Get monthly production and revenue trends"""
    try:
        months = int(request.args.get('months', 6))

        with get_db_cursor() as cursor:
            cursor.execute("""
                SELECT
                    DATE_TRUNC('month', report_date) as month,
                    COUNT(*) as report_count,
                    COALESCE(SUM(quantity_produced), 0) as total_quantity,
                    COALESCE(SUM(total_value), 0) as total_value,
                    COALESCE(SUM(royalty_due), 0) as royalties_due
                FROM production_reports
                WHERE report_date >= NOW() - INTERVAL '%s months'
                GROUP BY DATE_TRUNC('month', report_date)
                ORDER BY month ASC
            """ % months)

            trends = []
            for row in cursor.fetchall():
                trends.append({
                    'month': row['month'].strftime('%Y-%m'),
                    'report_count': row['report_count'],
                    'total_quantity': float(row['total_quantity']),
                    'total_value': float(row['total_value']),
                    'royalties_due': float(row['royalties_due'])
                })

            return jsonify({
                'success': True,
                'trends': trends
            }), 200

    except Exception as e:
        return jsonify({'error': str(e)}), 500

@analytics_bp.route('/company-rankings', methods=['GET'])
@jwt_required()
def get_company_rankings():
    """Get top companies by revenue"""
    try:
        limit = int(request.args.get('limit', 10))

        with get_db_cursor() as cursor:
            cursor.execute("""
                SELECT
                    c.name as company_name,
                    COUNT(pr.id) as total_reports,
                    COALESCE(SUM(pr.total_value), 0) as total_revenue,
                    COALESCE(SUM(pr.quantity_produced), 0) as total_production
                FROM mining_companies c
                LEFT JOIN production_reports pr ON c.id = pr.company_id
                GROUP BY c.id, c.name
                ORDER BY total_revenue DESC
                LIMIT %s
            """, (limit,))

            rankings = []
            for idx, row in enumerate(cursor.fetchall(), 1):
                rankings.append({
                    'rank': idx,
                    'company_name': row['company_name'],
                    'total_reports': row['total_reports'],
                    'total_revenue': float(row['total_revenue']),
                    'total_production': float(row['total_production'])
                })

            return jsonify({
                'success': True,
                'rankings': rankings
            }), 200

    except Exception as e:
        return jsonify({'error': str(e)}), 500

@analytics_bp.route('/compliance-overview', methods=['GET'])
@jwt_required()
@require_role(['admin', 'regulator'])
def get_compliance_overview():
    """Get royalty compliance overview"""
    try:
        with get_db_cursor() as cursor:
            # Overall compliance rate
            cursor.execute("""
                SELECT
                    COALESCE(SUM(royalty_due), 0) as total_due,
                    COALESCE(SUM(royalty_paid), 0) as total_paid
                FROM production_reports
            """)
            row = cursor.fetchone()
            total_due = float(row['total_due'])
            total_paid = float(row['total_paid'])

            compliance_rate = (total_paid / total_due * 100) if total_due > 0 else 100

            # Companies with underpayment
            cursor.execute("""
                SELECT
                    c.name as company_name,
                    COALESCE(SUM(pr.royalty_due), 0) as total_due,
                    COALESCE(SUM(pr.royalty_paid), 0) as total_paid,
                    COALESCE(SUM(pr.royalty_due - pr.royalty_paid), 0) as shortfall
                FROM mining_companies c
                JOIN production_reports pr ON c.id = pr.company_id
                GROUP BY c.id, c.name
                HAVING SUM(pr.royalty_due) > SUM(pr.royalty_paid)
                ORDER BY shortfall DESC
                LIMIT 10
            """)

            underpaying_companies = []
            for row in cursor.fetchall():
                underpaying_companies.append({
                    'company_name': row['company_name'],
                    'total_due': float(row['total_due']),
                    'total_paid': float(row['total_paid']),
                    'shortfall': float(row['shortfall'])
                })

            return jsonify({
                'success': True,
                'compliance': {
                    'overall_compliance_rate': round(compliance_rate, 2),
                    'total_royalties_due': total_due,
                    'total_royalties_paid': total_paid,
                    'total_shortfall': total_due - total_paid,
                    'underpaying_companies': underpaying_companies
                }
            }), 200

    except Exception as e:
        return jsonify({'error': str(e)}), 500

@analytics_bp.route('/royalties', methods=['GET'])
@jwt_required()
def get_royalties():
    """Get royalties analytics data for charts"""
    try:
        period = request.args.get('period', 'monthly')
        year = int(request.args.get('year', datetime.now().year))

        with get_db_cursor() as cursor:
            trend_data = []

            if period == 'monthly':
                # Get monthly data for the specified year
                cursor.execute("""
                    SELECT
                        EXTRACT(MONTH FROM report_date) as month,
                        COALESCE(SUM(royalty_due), 0) as total
                    FROM production_reports
                    WHERE EXTRACT(YEAR FROM report_date) = %s
                    GROUP BY EXTRACT(MONTH FROM report_date)
                    ORDER BY month ASC
                """, (year,))

                monthly_data = cursor.fetchall()
                trend_data = [
                    {
                        'month': calendar.month_abbr[int(row['month'])],
                        'amount': float(row['total'])
                    }
                    for row in monthly_data
                ]
            else:
                # Get yearly data
                cursor.execute("""
                    SELECT
                        EXTRACT(YEAR FROM report_date) as year,
                        COALESCE(SUM(royalty_due), 0) as total
                    FROM production_reports
                    GROUP BY EXTRACT(YEAR FROM report_date)
                    ORDER BY year ASC
                """)

                yearly_data = cursor.fetchall()
                trend_data = [
                    {
                        'year': str(int(row['year'])),
                        'amount': float(row['total'])
                    }
                    for row in yearly_data
                ]

            # Royalties by mineral type
            cursor.execute("""
                SELECT
                    mineral_type,
                    COALESCE(SUM(royalty_due), 0) as total
                FROM production_reports
                WHERE EXTRACT(YEAR FROM report_date) = %s
                GROUP BY mineral_type
                ORDER BY total DESC
            """, (year,))

            mineral_data = [
                {
                    'mineral': row['mineral_type'],
                    'amount': float(row['total'])
                }
                for row in cursor.fetchall()
            ]

            # Royalties by company (top 5)
            cursor.execute("""
                SELECT
                    c.name,
                    COALESCE(SUM(pr.royalty_due), 0) as total
                FROM mining_companies c
                LEFT JOIN production_reports pr ON c.id = pr.company_id
                WHERE EXTRACT(YEAR FROM pr.report_date) = %s
                GROUP BY c.id, c.name
                ORDER BY total DESC
                LIMIT 5
            """, (year,))

            company_data = [
                {
                    'company': row['name'],
                    'amount': float(row['total'])
                }
                for row in cursor.fetchall()
            ]

            # Calculate totals
            total_amount = sum(item['amount'] for item in trend_data)
            this_month = trend_data[-1]['amount'] if trend_data else 0

            return jsonify({
                'success': True,
                'data': {
                    'trend': trend_data,
                    'by_mineral': mineral_data,
                    'by_company': company_data,
                    'total': total_amount,
                    'this_month': this_month
                }
            }), 200

    except Exception as e:
        return jsonify({'error': str(e)}), 500

@analytics_bp.route('/revenue', methods=['GET'])
@jwt_required()
def get_revenue():
    """Get revenue analytics data for charts"""
    try:
        period = request.args.get('period', 'monthly')
        year = int(request.args.get('year', datetime.now().year))

        with get_db_cursor() as cursor:
            trend_data = []

            if period == 'monthly':
                # Get monthly revenue data
                cursor.execute("""
                    SELECT
                        EXTRACT(MONTH FROM report_date) as month,
                        COALESCE(SUM(total_value), 0) as total
                    FROM production_reports
                    WHERE EXTRACT(YEAR FROM report_date) = %s
                    GROUP BY EXTRACT(MONTH FROM report_date)
                    ORDER BY month ASC
                """, (year,))

                monthly_data = cursor.fetchall()
                trend_data = [
                    {
                        'month': calendar.month_abbr[int(row['month'])],
                        'amount': float(row['total'])
                    }
                    for row in monthly_data
                ]
            else:
                # Get yearly revenue data
                cursor.execute("""
                    SELECT
                        EXTRACT(YEAR FROM report_date) as year,
                        COALESCE(SUM(total_value), 0) as total
                    FROM production_reports
                    GROUP BY EXTRACT(YEAR FROM report_date)
                    ORDER BY year ASC
                """)

                yearly_data = cursor.fetchall()
                trend_data = [
                    {
                        'year': str(int(row['year'])),
                        'amount': float(row['total'])
                    }
                    for row in yearly_data
                ]

            # Revenue by mineral type
            cursor.execute("""
                SELECT
                    mineral_type,
                    COALESCE(SUM(total_value), 0) as total
                FROM production_reports
                WHERE EXTRACT(YEAR FROM report_date) = %s
                GROUP BY mineral_type
                ORDER BY total DESC
            """, (year,))

            mineral_data = [
                {
                    'mineral': row['mineral_type'],
                    'amount': float(row['total'])
                }
                for row in cursor.fetchall()
            ]

            # Calculate total and simple projection (10% growth)
            total_revenue = sum(item['amount'] for item in trend_data)
            projected_revenue = total_revenue * 1.10

            return jsonify({
                'success': True,
                'data': {
                    'trend': trend_data,
                    'by_mineral': mineral_data,
                    'total': total_revenue,
                    'projected': projected_revenue
                }
            }), 200

    except Exception as e:
        return jsonify({'error': str(e)}), 500

@analytics_bp.route('/fraud-stats', methods=['GET'])
@jwt_required()
def get_fraud_stats():
    """Get fraud detection statistics"""
    try:
        period = request.args.get('period', 'monthly')
        year = int(request.args.get('year', datetime.now().year))

        with get_db_cursor() as cursor:
            # For now, return sample data structure
            # This should be replaced with actual fraud detection data
            # when ML fraud detection is implemented

            trend_data = []
            if period == 'monthly':
                # Sample monthly fraud detection trend
                for month_num in range(1, 13):
                    trend_data.append({
                        'month': calendar.month_abbr[month_num],
                        'count': 0  # Replace with actual fraud detection counts
                    })

            # Risk distribution
            # This should query actual fraud risk scores from ML predictions
            risk_distribution = {
                'high': 0,
                'medium': 0,
                'low': 0,
                'clean': 0
            }

            # Count reports and categorize by risk (placeholder logic)
            cursor.execute("""
                SELECT COUNT(*) as total
                FROM production_reports
                WHERE EXTRACT(YEAR FROM report_date) = %s
            """, (year,))

            total_reports = cursor.fetchone()['total']
            # Simple distribution - replace with actual ML predictions
            risk_distribution['clean'] = total_reports

            # Top companies flagged (placeholder)
            by_company = []

            return jsonify({
                'success': True,
                'data': {
                    'high_risk_count': risk_distribution['high'],
                    'trend': trend_data,
                    'by_company': by_company,
                    'risk_distribution': risk_distribution
                }
            }), 200

    except Exception as e:
        return jsonify({'error': str(e)}), 500
