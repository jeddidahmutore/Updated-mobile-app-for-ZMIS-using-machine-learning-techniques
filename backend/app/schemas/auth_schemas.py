"""
Authentication and user management schemas
"""
from typing import Optional
from pydantic import BaseModel, EmailStr, Field, field_validator
from datetime import datetime
import re


class UserRegisterSchema(BaseModel):
    """User registration request schema"""
    username: str = Field(..., min_length=3, max_length=50, description="Unique username")
    email: EmailStr = Field(..., description="Valid email address")
    password: str = Field(..., min_length=8, max_length=100, description="Strong password")
    role: str = Field(..., description="User role: admin, regulator, analyst, or inspector")

    @field_validator('username')
    @classmethod
    def validate_username(cls, v):
        """Validate username contains only alphanumeric characters and underscores"""
        if not re.match(r'^[a-zA-Z0-9_]+$', v):
            raise ValueError('Username must contain only letters, numbers, and underscores')
        return v

    @field_validator('password')
    @classmethod
    def validate_password(cls, v):
        """Validate password strength"""
        if len(v) < 8:
            raise ValueError('Password must be at least 8 characters long')
        if not re.search(r'[A-Z]', v):
            raise ValueError('Password must contain at least one uppercase letter')
        if not re.search(r'[a-z]', v):
            raise ValueError('Password must contain at least one lowercase letter')
        if not re.search(r'[0-9]', v):
            raise ValueError('Password must contain at least one digit')
        return v

    @field_validator('role')
    @classmethod
    def validate_role(cls, v):
        """Validate role is one of the allowed values"""
        allowed_roles = ['admin', 'regulator', 'analyst', 'inspector']
        if v not in allowed_roles:
            raise ValueError(f'Role must be one of: {", ".join(allowed_roles)}')
        return v

    class Config:
        json_schema_extra = {
            "example": {
                "username": "john_analyst",
                "email": "john@mining.gov.zm",
                "password": "SecurePass123",
                "role": "analyst"
            }
        }


class UserLoginSchema(BaseModel):
    """User login request schema"""
    username_or_email: str = Field(..., description="Username or email address")
    password: str = Field(..., description="User password")

    class Config:
        json_schema_extra = {
            "example": {
                "username_or_email": "john_analyst",
                "password": "SecurePass123"
            }
        }


class ChangePasswordSchema(BaseModel):
    """Change password request schema"""
    current_password: str = Field(..., description="Current password")
    new_password: str = Field(..., min_length=8, max_length=100, description="New password")

    @field_validator('new_password')
    @classmethod
    def validate_password(cls, v):
        """Validate password strength"""
        if len(v) < 8:
            raise ValueError('Password must be at least 8 characters long')
        if not re.search(r'[A-Z]', v):
            raise ValueError('Password must contain at least one uppercase letter')
        if not re.search(r'[a-z]', v):
            raise ValueError('Password must contain at least one lowercase letter')
        if not re.search(r'[0-9]', v):
            raise ValueError('Password must contain at least one digit')
        return v

    class Config:
        json_schema_extra = {
            "example": {
                "current_password": "OldPass123",
                "new_password": "NewSecurePass456"
            }
        }


class UserProfileSchema(BaseModel):
    """User profile response schema"""
    id: int = Field(..., description="User ID")
    username: str = Field(..., description="Username")
    email: EmailStr = Field(..., description="Email address")
    role: str = Field(..., description="User role")
    is_active: bool = Field(..., description="Whether user account is active")
    created_at: datetime = Field(..., description="Account creation timestamp")

    class Config:
        from_attributes = True
        json_schema_extra = {
            "example": {
                "id": 1,
                "username": "john_analyst",
                "email": "john@mining.gov.zm",
                "role": "analyst",
                "is_active": True,
                "created_at": "2025-01-01T10:00:00Z"
            }
        }


class TokenResponseSchema(BaseModel):
    """JWT token response schema"""
    access_token: str = Field(..., description="JWT access token")
    token_type: str = Field(default="Bearer", description="Token type")
    expires_in: Optional[int] = Field(None, description="Token expiration in seconds")
    user: UserProfileSchema = Field(..., description="User profile information")

    class Config:
        json_schema_extra = {
            "example": {
                "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
                "token_type": "Bearer",
                "expires_in": 86400,
                "user": {
                    "id": 1,
                    "username": "john_analyst",
                    "email": "john@mining.gov.zm",
                    "role": "analyst",
                    "is_active": True,
                    "created_at": "2025-01-01T10:00:00Z"
                }
            }
        }
