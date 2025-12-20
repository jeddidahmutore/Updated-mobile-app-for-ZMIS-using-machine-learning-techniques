from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity, get_jwt
from config.database import get_db_cursor
from datetime import datetime, date
import csv
import io

mining_bp = Blueprint('mining', __name__)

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

# Company Management
@mining_bp.route('/companies', methods=['GET'])
@jwt_required()
def get_companies():
    """Get all mining companies"""
    try:
        with get_db_cursor() as cursor:
            cursor.execute("""
                SELECT id, name, registration_number, contact_email, 
                       contact_phone, address, status, created_at
                FROM mining_companies
                ORDER BY name
            """)
            companies = cursor.fetchall()
            
            return jsonify({
                'companies': [dict(company) for company in companies]
            }), 200
            
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@mining_bp.route('/companies', methods=['POST'])
@jwt_required()
@require_role(['admin', 'regulator'])
def create_company():
    """Create a new mining company"""
    try:
        data = request.get_json()
        required_fields = ['name', 'registration_number']

        if not all(field in data for field in required_fields):
            return jsonify({'error': 'Missing required fields'}), 400

        with get_db_cursor() as cursor:
            cursor.execute("""
                INSERT INTO mining_companies
                (name, registration_number, contact_email, contact_phone, address, status)
                VALUES (%s, %s, %s, %s, %s, %s)
                RETURNING id, name, registration_number, contact_email, contact_phone, address, status, created_at
            """, (
                data['name'],
                data['registration_number'],
                data.get('contact_email'),
                data.get('contact_phone'),
                data.get('address'),
                data.get('status', 'active')
            ))

            company = cursor.fetchone()

            return jsonify({
                'message': 'Company created successfully',
                'company': dict(company)
            }), 201

    except Exception as e:
        return jsonify({'error': str(e)}), 500

# Production Reports
@mining_bp.route('/production-reports', methods=['GET'])
@jwt_required()
def get_production_reports():
    """Get production reports"""
    try:
        company_id = request.args.get('company_id')
        start_date = request.args.get('start_date')
        end_date = request.args.get('end_date')
        
        query = """
            SELECT pr.id, pr.report_date, pr.mineral_type, pr.quantity_produced,
                   pr.unit, pr.market_price, pr.total_value, pr.royalty_due,
                   pr.royalty_paid, pr.status,
                   c.name as company_name
            FROM production_reports pr
            JOIN mining_companies c ON pr.company_id = c.id
        """
        params = []
        
        conditions = []
        if company_id:
            conditions.append("pr.company_id = %s")
            params.append(company_id)
        if start_date:
            conditions.append("pr.report_date >= %s")
            params.append(start_date)
        if end_date:
            conditions.append("pr.report_date <= %s")
            params.append(end_date)
        
        if conditions:
            query += " WHERE " + " AND ".join(conditions)
        
        query += " ORDER BY pr.report_date DESC"
        
        with get_db_cursor() as cursor:
            cursor.execute(query, params)
            reports = cursor.fetchall()
            
            return jsonify({
                'reports': [dict(report) for report in reports]
            }), 200
            
    except Exception as e:
        return jsonify({'error': str(e)}), 500

@mining_bp.route('/production-reports', methods=['POST'])
@jwt_required()
def submit_production_report():
    """Submit a production report"""
    try:
        user_id = int(get_jwt_identity())  # Convert string to int
        data = request.get_json()
        
        required_fields = ['company_id', 'report_date', 'mineral_type', 
                          'quantity_produced', 'unit', 'market_price']
        
        if not all(field in data for field in required_fields):
            return jsonify({'error': 'Missing required fields'}), 400
        
        # Calculate total value and royalty
        quantity = float(data['quantity_produced'])
        price = float(data['market_price'])
        total_value = quantity * price
        royalty_rate = 0.06  # 6% royalty rate
        royalty_due = total_value * royalty_rate
        
        with get_db_cursor() as cursor:
            cursor.execute("""
                INSERT INTO production_reports 
                (company_id, report_date, mineral_type, quantity_produced, 
                 unit, market_price, total_value, royalty_due, submitted_by)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s) RETURNING id
            """, (
                data['company_id'],
                data['report_date'],
                data['mineral_type'],
                quantity,
                data['unit'],
                price,
                total_value,
                royalty_due,
                user_id
            ))
            
            report_id = cursor.fetchone()['id']
            
            return jsonify({
                'message': 'Production report submitted successfully',
                'report_id': report_id,
                'total_value': total_value,
                'royalty_due': royalty_due
            }), 201

    except Exception as e:
        return jsonify({'error': str(e)}), 500

@mining_bp.route('/production-reports/<int:report_id>', methods=['PUT'])
@jwt_required()
@require_role(['admin', 'regulator'])
def update_report_status(report_id):
    """Update production report status (approve/reject)"""
    try:
        user_id = int(get_jwt_identity())
        data = request.get_json()

        if 'status' not in data:
            return jsonify({'error': 'Status field is required'}), 400

        new_status = data['status'].lower()
        if new_status not in ['pending', 'approved', 'rejected']:
            return jsonify({'error': 'Invalid status. Must be pending, approved, or rejected'}), 400

        with get_db_cursor() as cursor:
            # Check if report exists
            cursor.execute("SELECT id FROM production_reports WHERE id = %s", (report_id,))
            if not cursor.fetchone():
                return jsonify({'error': 'Report not found'}), 404

            # Update status only (columns approved_by and approved_at may not exist)
            cursor.execute("""
                UPDATE production_reports
                SET status = %s
                WHERE id = %s
            """, (new_status, report_id))

            # Fetch updated report
            cursor.execute("""
                SELECT pr.id, pr.company_id, pr.report_date, pr.mineral_type,
                       pr.quantity_produced, pr.unit, pr.market_price, pr.total_value,
                       pr.royalty_due, pr.royalty_paid, pr.status, pr.submitted_by,
                       pr.created_at,
                       c.name as company_name
                FROM production_reports pr
                JOIN mining_companies c ON pr.company_id = c.id
                WHERE pr.id = %s
            """, (report_id,))

            report = cursor.fetchone()

            return jsonify({
                'message': f'Report status updated to {new_status}',
                'report': dict(report)
            }), 200

    except Exception as e:
        return jsonify({'error': str(e)}), 500

@mining_bp.route('/production-reports/<int:report_id>', methods=['GET'])
@jwt_required()
def get_report_by_id(report_id):
    """Get a single production report by ID"""
    try:
        with get_db_cursor() as cursor:
            cursor.execute("""
                SELECT pr.id, pr.company_id, pr.report_date, pr.mineral_type,
                       pr.quantity_produced, pr.unit, pr.market_price, pr.total_value,
                       pr.royalty_due, pr.royalty_paid, pr.status, pr.submitted_by,
                       pr.created_at,
                       c.name as company_name
                FROM production_reports pr
                JOIN mining_companies c ON pr.company_id = c.id
                WHERE pr.id = %s
            """, (report_id,))

            report = cursor.fetchone()

            if not report:
                return jsonify({'error': 'Report not found'}), 404

            return jsonify({
                'report': dict(report)
            }), 200

    except Exception as e:
        return jsonify({'error': str(e)}), 500

@mining_bp.route('/production-reports/bulk-upload', methods=['POST'])
@jwt_required()
def bulk_upload_reports():
    """Bulk upload production reports from CSV file"""
    try:
        user_id = int(get_jwt_identity())

        # Check if CSV data is provided in the request
        if 'csv_data' not in request.json:
            return jsonify({'error': 'CSV data is required'}), 400

        csv_content = request.json['csv_data']

        # Parse CSV data
        csv_file = io.StringIO(csv_content)
        csv_reader = csv.DictReader(csv_file)

        # Expected CSV columns
        required_columns = ['company_id', 'report_date', 'mineral_type',
                           'quantity_produced', 'unit', 'market_price']

        # Validate headers
        if not all(col in csv_reader.fieldnames for col in required_columns):
            return jsonify({
                'error': 'Invalid CSV format',
                'message': f'Required columns: {", ".join(required_columns)}',
                'found_columns': csv_reader.fieldnames
            }), 400

        success_count = 0
        error_count = 0
        errors = []

        with get_db_cursor() as cursor:
            for row_num, row in enumerate(csv_reader, start=2):  # Start at 2 (1 is header)
                try:
                    # Validate required fields
                    if not all(row.get(field) for field in required_columns):
                        errors.append({
                            'row': row_num,
                            'error': 'Missing required fields',
                            'data': row
                        })
                        error_count += 1
                        continue

                    # Calculate total value and royalty
                    quantity = float(row['quantity_produced'])
                    price = float(row['market_price'])
                    total_value = quantity * price
                    royalty_rate = 0.06  # 6% royalty rate
                    royalty_due = total_value * royalty_rate

                    # Insert report
                    cursor.execute("""
                        INSERT INTO production_reports
                        (company_id, report_date, mineral_type, quantity_produced,
                         unit, market_price, total_value, royalty_due, submitted_by)
                        VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
                    """, (
                        int(row['company_id']),
                        row['report_date'],
                        row['mineral_type'],
                        quantity,
                        row['unit'],
                        price,
                        total_value,
                        royalty_due,
                        user_id
                    ))

                    success_count += 1

                except ValueError as ve:
                    errors.append({
                        'row': row_num,
                        'error': f'Invalid data format: {str(ve)}',
                        'data': row
                    })
                    error_count += 1
                except Exception as e:
                    errors.append({
                        'row': row_num,
                        'error': str(e),
                        'data': row
                    })
                    error_count += 1

        return jsonify({
            'message': f'Bulk upload completed',
            'success_count': success_count,
            'error_count': error_count,
            'errors': errors if errors else None
        }), 201 if success_count > 0 else 400

    except Exception as e:
        return jsonify({'error': f'Failed to process CSV: {str(e)}'}), 500
