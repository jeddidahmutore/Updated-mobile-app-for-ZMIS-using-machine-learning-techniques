from flask import Blueprint, request, jsonify
from flask_jwt_extended import create_access_token, jwt_required, get_jwt_identity
from werkzeug.security import generate_password_hash, check_password_hash
from config.database import get_db_cursor
from app.utils.responses import success_response, created_response, error_response
from app.utils.exceptions import ValidationError, AuthenticationError, ConflictError

auth_bp = Blueprint('auth', __name__)

@auth_bp.route('/register', methods=['POST'])
def register():
    """Register a new user"""
    try:
        data = request.get_json()
        username = data.get('username')
        email = data.get('email')
        password = data.get('password')
        role = data.get('role', 'analyst')

        if not all([username, email, password]):
            raise ValidationError('Missing required fields: username, email, and password are required')

        # Hash password
        password_hash = generate_password_hash(password)

        with get_db_cursor() as cursor:
            # Check if user exists
            cursor.execute(
                "SELECT id FROM users WHERE username = %s OR email = %s",
                (username, email)
            )
            if cursor.fetchone():
                raise ConflictError('Username or email already exists')

            # Create user
            cursor.execute("""
                INSERT INTO users (username, email, password_hash, role)
                VALUES (%s, %s, %s, %s) RETURNING id, username, email, role, created_at, is_active
            """, (username, email, password_hash, role))

            user = cursor.fetchone()

            # Create access token (identity must be string)
            access_token = create_access_token(
                identity=str(user['id']),
                additional_claims={
                    'username': user['username'],
                    'role': user['role']
                }
            )

            response_data = {
                'access_token': access_token,
                'token_type': 'Bearer',
                'user': dict(user)
            }

            return created_response(response_data, 'User registered successfully')

    except (ValidationError, ConflictError) as e:
        return error_response(str(e), e.error_code, e.status_code)
    except Exception as e:
        return error_response(f'Registration failed: {str(e)}', 'REGISTRATION_ERROR', 500)

@auth_bp.route('/login', methods=['POST'])
def login():
    """User login"""
    try:
        data = request.get_json()
        username_or_email = data.get('username_or_email')
        password = data.get('password')

        if not all([username_or_email, password]):
            raise ValidationError('Missing required fields: username_or_email and password are required')

        with get_db_cursor() as cursor:
            cursor.execute("""
                SELECT id, username, email, password_hash, role, is_active, created_at
                FROM users WHERE username = %s OR email = %s
            """, (username_or_email, username_or_email))

            user = cursor.fetchone()

            if not user or not user['is_active']:
                raise AuthenticationError('Invalid credentials')

            if not check_password_hash(user['password_hash'], password):
                raise AuthenticationError('Invalid credentials')

            # Create access token (identity must be string)
            access_token = create_access_token(
                identity=str(user['id']),
                additional_claims={
                    'username': user['username'],
                    'role': user['role']
                }
            )

            response_data = {
                'access_token': access_token,
                'token_type': 'Bearer',
                'user': {
                    'id': user['id'],
                    'username': user['username'],
                    'email': user['email'],
                    'role': user['role'],
                    'is_active': user['is_active'],
                    'created_at': user['created_at'].isoformat() if user['created_at'] else None
                }
            }

            return success_response(response_data, 'Login successful')

    except (ValidationError, AuthenticationError) as e:
        return error_response(str(e), e.error_code, e.status_code)
    except Exception as e:
        return error_response(f'Login failed: {str(e)}', 'LOGIN_ERROR', 500)

@auth_bp.route('/profile', methods=['GET'])
@jwt_required()
def get_profile():
    """Get user profile"""
    try:
        user_id = int(get_jwt_identity())  # Convert string to int

        with get_db_cursor() as cursor:
            cursor.execute("""
                SELECT id, username, email, role, created_at, is_active
                FROM users WHERE id = %s AND is_active = TRUE
            """, (user_id,))

            user = cursor.fetchone()

            if not user:
                from app.utils.exceptions import NotFoundError
                raise NotFoundError('User not found')

            user_data = dict(user)
            if user_data.get('created_at'):
                user_data['created_at'] = user_data['created_at'].isoformat()

            return success_response(user_data, 'Profile retrieved successfully')

    except Exception as e:
        return error_response(f'Failed to get profile: {str(e)}', 'PROFILE_ERROR', 500)

@auth_bp.route('/change-password', methods=['POST'])
@jwt_required()
def change_password():
    """Change user password"""
    try:
        user_id = int(get_jwt_identity())  # Convert string to int
        data = request.get_json()
        current_password = data.get('current_password')
        new_password = data.get('new_password')

        if not all([current_password, new_password]):
            raise ValidationError('Missing required fields: current_password and new_password are required')

        with get_db_cursor() as cursor:
            # Verify current password
            cursor.execute(
                "SELECT password_hash FROM users WHERE id = %s",
                (user_id,)
            )
            user = cursor.fetchone()

            if not user or not check_password_hash(user['password_hash'], current_password):
                raise AuthenticationError('Invalid current password')

            # Update password
            new_password_hash = generate_password_hash(new_password)
            cursor.execute(
                "UPDATE users SET password_hash = %s WHERE id = %s",
                (new_password_hash, user_id)
            )

            return success_response(None, 'Password updated successfully')

    except (ValidationError, AuthenticationError) as e:
        return error_response(str(e), e.error_code, e.status_code)
    except Exception as e:
        return error_response(f'Failed to change password: {str(e)}', 'PASSWORD_CHANGE_ERROR', 500)

@auth_bp.route('/admin/reset-user-password', methods=['POST'])
@jwt_required()
def admin_reset_user_password():
    """Admin-only endpoint to reset any user's password"""
    try:
        # Get admin user info from JWT
        admin_id = int(get_jwt_identity())

        with get_db_cursor() as cursor:
            # Verify admin role
            cursor.execute("SELECT role FROM users WHERE id = %s", (admin_id,))
            admin = cursor.fetchone()

            if not admin or admin['role'] != 'admin':
                from app.utils.exceptions import ForbiddenError
                raise ForbiddenError('Only administrators can reset user passwords')

            # Get request data
            data = request.get_json()
            target_user_id = data.get('user_id')
            new_password = data.get('new_password')

            if not all([target_user_id, new_password]):
                raise ValidationError('Missing required fields: user_id and new_password are required')

            # Verify target user exists
            cursor.execute("SELECT id, username, email FROM users WHERE id = %s", (target_user_id,))
            target_user = cursor.fetchone()

            if not target_user:
                from app.utils.exceptions import NotFoundError
                raise NotFoundError('User not found')

            # Update password
            new_password_hash = generate_password_hash(new_password)
            cursor.execute(
                "UPDATE users SET password_hash = %s WHERE id = %s",
                (new_password_hash, target_user_id)
            )

            return success_response(
                {'user_id': target_user_id, 'username': target_user['username']},
                f"Password reset successfully for user {target_user['username']}"
            )

    except (ValidationError, AuthenticationError) as e:
        return error_response(str(e), e.error_code, e.status_code)
    except Exception as e:
        return error_response(f'Failed to reset password: {str(e)}', 'PASSWORD_RESET_ERROR', 500)

@auth_bp.route('/admin/users', methods=['GET'])
@jwt_required()
def get_all_users():
    """Admin-only endpoint to get all users"""
    try:
        # Get admin user info from JWT
        admin_id = int(get_jwt_identity())

        with get_db_cursor() as cursor:
            # Verify admin role
            cursor.execute("SELECT role FROM users WHERE id = %s", (admin_id,))
            admin = cursor.fetchone()

            if not admin or admin['role'] != 'admin':
                from app.utils.exceptions import ForbiddenError
                raise ForbiddenError('Only administrators can view all users')

            # Get all users
            cursor.execute("""
                SELECT id, username, email, role, is_active, created_at
                FROM users
                ORDER BY created_at DESC
            """)

            users = cursor.fetchall()
            users_list = []
            for user in users:
                user_dict = dict(user)
                if user_dict.get('created_at'):
                    user_dict['created_at'] = user_dict['created_at'].isoformat()
                users_list.append(user_dict)

            return success_response(users_list, 'Users retrieved successfully')

    except Exception as e:
        return error_response(f'Failed to get users: {str(e)}', 'GET_USERS_ERROR', 500)
