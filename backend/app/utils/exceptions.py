"""
Custom exceptions for the application
"""
from typing import Optional, List, Dict, Any


class APIException(Exception):
    """Base API exception class"""

    def __init__(
        self,
        message: str,
        status_code: int = 500,
        error_code: Optional[str] = None,
        details: Optional[List[Dict[str, Any]]] = None
    ):
        self.message = message
        self.status_code = status_code
        self.error_code = error_code or self.__class__.__name__.upper()
        self.details = details or []
        super().__init__(self.message)


class ValidationError(APIException):
    """Validation error exception"""

    def __init__(self, message: str = "Validation error", details: Optional[List[Dict[str, Any]]] = None):
        super().__init__(
            message=message,
            status_code=400,
            error_code="VALIDATION_ERROR",
            details=details
        )


class AuthenticationError(APIException):
    """Authentication error exception"""

    def __init__(self, message: str = "Authentication failed"):
        super().__init__(
            message=message,
            status_code=401,
            error_code="AUTHENTICATION_ERROR"
        )


class AuthorizationError(APIException):
    """Authorization error exception"""

    def __init__(self, message: str = "You don't have permission to access this resource"):
        super().__init__(
            message=message,
            status_code=403,
            error_code="AUTHORIZATION_ERROR"
        )


class NotFoundError(APIException):
    """Resource not found exception"""

    def __init__(self, message: str = "Resource not found", resource_type: Optional[str] = None):
        if resource_type:
            message = f"{resource_type} not found"
        super().__init__(
            message=message,
            status_code=404,
            error_code="NOT_FOUND_ERROR"
        )


class ConflictError(APIException):
    """Resource conflict exception (e.g., duplicate entry)"""

    def __init__(self, message: str = "Resource already exists"):
        super().__init__(
            message=message,
            status_code=409,
            error_code="CONFLICT_ERROR"
        )


class DatabaseError(APIException):
    """Database operation error exception"""

    def __init__(self, message: str = "Database operation failed"):
        super().__init__(
            message=message,
            status_code=500,
            error_code="DATABASE_ERROR"
        )


class MLModelError(APIException):
    """ML model operation error exception"""

    def __init__(self, message: str = "ML model operation failed"):
        super().__init__(
            message=message,
            status_code=500,
            error_code="ML_MODEL_ERROR"
        )


class InsufficientDataError(APIException):
    """Insufficient data for operation exception"""

    def __init__(self, message: str = "Insufficient data to perform this operation"):
        super().__init__(
            message=message,
            status_code=422,
            error_code="INSUFFICIENT_DATA_ERROR"
        )
