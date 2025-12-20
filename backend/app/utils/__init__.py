"""
Utility modules for the application
"""
from .exceptions import (
    APIException,
    ValidationError,
    AuthenticationError,
    AuthorizationError,
    NotFoundError,
    ConflictError,
    DatabaseError,
    MLModelError,
    InsufficientDataError
)
from .responses import (
    success_response,
    paginated_response,
    created_response,
    no_content_response,
    error_response
)
from .pagination import (
    get_pagination_params,
    build_pagination_sql,
    build_filter_conditions,
    build_order_by,
    calculate_total_pages,
    get_search_param,
    QueryBuilder
)
from .error_handlers import register_error_handlers

__all__ = [
    # Exceptions
    'APIException',
    'ValidationError',
    'AuthenticationError',
    'AuthorizationError',
    'NotFoundError',
    'ConflictError',
    'DatabaseError',
    'MLModelError',
    'InsufficientDataError',
    # Responses
    'success_response',
    'paginated_response',
    'created_response',
    'no_content_response',
    'error_response',
    # Pagination
    'get_pagination_params',
    'build_pagination_sql',
    'build_filter_conditions',
    'build_order_by',
    'calculate_total_pages',
    'get_search_param',
    'QueryBuilder',
    # Error handlers
    'register_error_handlers'
]
