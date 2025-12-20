"""
Authentication service layer - Business logic for user authentication
"""
from werkzeug.security import generate_password_hash, check_password_hash
from flask_jwt_extended import create_access_token
from config.database import get_db_cursor
from app.utils.exceptions import (
    AuthenticationError,
    ConflictError,
    NotFoundError,
    ValidationError
)
from typing import Dict, Any, Optional


class AuthService:
    """Service class for authentication operations"""

    @staticmethod
    def register_user(username: str, email: str, password: str, role: str) -> Dict[str, Any]:
        """
        Register a new user

        Args:
            username: Unique username
            email: User email
            password: User password
            role: User role

        Returns:
            Created user data

        Raises:
            ConflictError: If username or email already exists
            ValidationError: If input validation fails
        """
        # Hash password
        password_hash = generate_password_hash(password)

        try:
            with get_db_cursor() as cursor:
                # Check if username or email already exists
                cursor.execute(
                    "SELECT id FROM users WHERE username = %s OR email = %s",
                    (username, email)
                )
                if cursor.fetchone():
                    raise ConflictError("Username or email already exists")

                # Insert new user
                cursor.execute(
                    """
                    INSERT INTO users (username, email, password_hash, role)
                    VALUES (%s, %s, %s, %s)
                    RETURNING id, username, email, role, created_at, is_active
                    """,
                    (username, email, password_hash, role)
                )
                user = cursor.fetchone()
                return dict(user)

        except ConflictError:
            raise
        except Exception as e:
            raise Exception(f"Failed to register user: {str(e)}")

    @staticmethod
    def authenticate_user(username_or_email: str, password: str) -> tuple[Dict[str, Any], str]:
        """
        Authenticate user and generate JWT token

        Args:
            username_or_email: Username or email
            password: User password

        Returns:
            Tuple of (user_data, access_token)

        Raises:
            AuthenticationError: If credentials are invalid
        """
        try:
            with get_db_cursor() as cursor:
                # Find user by username or email
                cursor.execute(
                    """
                    SELECT id, username, email, password_hash, role, is_active, created_at
                    FROM users
                    WHERE username = %s OR email = %s
                    """,
                    (username_or_email, username_or_email)
                )
                user = cursor.fetchone()

                if not user:
                    raise AuthenticationError("Invalid credentials")

                # Check if user is active
                if not user['is_active']:
                    raise AuthenticationError("User account is inactive")

                # Verify password
                if not check_password_hash(user['password_hash'], password):
                    raise AuthenticationError("Invalid credentials")

                # Generate JWT token with user claims
                additional_claims = {
                    'username': user['username'],
                    'role': user['role']
                }
                access_token = create_access_token(
                    identity=user['id'],
                    additional_claims=additional_claims
                )

                # Remove password hash from user data
                user_data = {k: v for k, v in user.items() if k != 'password_hash'}

                return user_data, access_token

        except AuthenticationError:
            raise
        except Exception as e:
            raise Exception(f"Authentication failed: {str(e)}")

    @staticmethod
    def get_user_profile(user_id: int) -> Dict[str, Any]:
        """
        Get user profile by ID

        Args:
            user_id: User ID

        Returns:
            User profile data

        Raises:
            NotFoundError: If user not found
        """
        try:
            with get_db_cursor() as cursor:
                cursor.execute(
                    """
                    SELECT id, username, email, role, is_active, created_at
                    FROM users
                    WHERE id = %s
                    """,
                    (user_id,)
                )
                user = cursor.fetchone()

                if not user:
                    raise NotFoundError(resource_type="User")

                return dict(user)

        except NotFoundError:
            raise
        except Exception as e:
            raise Exception(f"Failed to get user profile: {str(e)}")

    @staticmethod
    def change_password(user_id: int, current_password: str, new_password: str) -> bool:
        """
        Change user password

        Args:
            user_id: User ID
            current_password: Current password
            new_password: New password

        Returns:
            True if password changed successfully

        Raises:
            AuthenticationError: If current password is incorrect
            NotFoundError: If user not found
        """
        try:
            with get_db_cursor() as cursor:
                # Get current password hash
                cursor.execute(
                    "SELECT password_hash FROM users WHERE id = %s",
                    (user_id,)
                )
                user = cursor.fetchone()

                if not user:
                    raise NotFoundError(resource_type="User")

                # Verify current password
                if not check_password_hash(user['password_hash'], current_password):
                    raise AuthenticationError("Current password is incorrect")

                # Update password
                new_password_hash = generate_password_hash(new_password)
                cursor.execute(
                    "UPDATE users SET password_hash = %s WHERE id = %s",
                    (new_password_hash, user_id)
                )

                return True

        except (AuthenticationError, NotFoundError):
            raise
        except Exception as e:
            raise Exception(f"Failed to change password: {str(e)}")

    @staticmethod
    def get_user_by_username(username: str) -> Optional[Dict[str, Any]]:
        """
        Get user by username

        Args:
            username: Username

        Returns:
            User data or None if not found
        """
        try:
            with get_db_cursor() as cursor:
                cursor.execute(
                    """
                    SELECT id, username, email, role, is_active, created_at
                    FROM users
                    WHERE username = %s
                    """,
                    (username,)
                )
                user = cursor.fetchone()
                return dict(user) if user else None

        except Exception as e:
            raise Exception(f"Failed to get user: {str(e)}")
