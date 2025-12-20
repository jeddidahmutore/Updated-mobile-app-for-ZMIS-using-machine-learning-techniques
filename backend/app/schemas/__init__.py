"""
Pydantic schemas for request/response validation
"""
from .auth_schemas import (
    UserRegisterSchema,
    UserLoginSchema,
    UserProfileSchema,
    ChangePasswordSchema,
    TokenResponseSchema
)
from .mining_schemas import (
    CompanyCreateSchema,
    CompanySchema,
    ProductionReportCreateSchema,
    ProductionReportSchema,
    ProductionReportFilterSchema
)
from .ml_schemas import (
    RevenuePredictionRequestSchema,
    RevenuePredictionResponseSchema,
    FraudDetectionRequestSchema,
    FraudDetectionResponseSchema,
    ModelPerformanceSchema
)
from .common_schemas import (
    ApiResponse,
    PaginatedResponse,
    ErrorResponse
)

__all__ = [
    # Auth
    'UserRegisterSchema',
    'UserLoginSchema',
    'UserProfileSchema',
    'ChangePasswordSchema',
    'TokenResponseSchema',
    # Mining
    'CompanyCreateSchema',
    'CompanySchema',
    'ProductionReportCreateSchema',
    'ProductionReportSchema',
    'ProductionReportFilterSchema',
    # ML
    'RevenuePredictionRequestSchema',
    'RevenuePredictionResponseSchema',
    'FraudDetectionRequestSchema',
    'FraudDetectionResponseSchema',
    'ModelPerformanceSchema',
    # Common
    'ApiResponse',
    'PaginatedResponse',
    'ErrorResponse'
]
