"""
Utility functions for standardized API responses
"""
from flask import jsonify
from typing import Any, Optional, List
from datetime import datetime
import math


def success_response(
    data: Any = None,
    message: str = "Operation successful",
    status_code: int = 200
):
    """
    Create a standardized success response

    Args:
        data: Response data payload
        message: Success message
        status_code: HTTP status code

    Returns:
        Flask JSON response with standardized format
    """
    response = {
        'success': True,
        'message': message,
        'data': data,
        'timestamp': datetime.utcnow().isoformat() + 'Z'
    }
    return jsonify(response), status_code


def paginated_response(
    data: List[Any],
    page: int,
    per_page: int,
    total_items: int,
    message: str = "Data retrieved successfully",
    status_code: int = 200
):
    """
    Create a standardized paginated response

    Args:
        data: List of items for current page
        page: Current page number
        per_page: Items per page
        total_items: Total number of items
        message: Success message
        status_code: HTTP status code

    Returns:
        Flask JSON response with pagination metadata
    """
    total_pages = math.ceil(total_items / per_page) if per_page > 0 else 0

    response = {
        'success': True,
        'message': message,
        'data': data,
        'pagination': {
            'page': page,
            'per_page': per_page,
            'total_items': total_items,
            'total_pages': total_pages,
            'has_next': page < total_pages,
            'has_prev': page > 1
        },
        'timestamp': datetime.utcnow().isoformat() + 'Z'
    }
    return jsonify(response), status_code


def created_response(
    data: Any = None,
    message: str = "Resource created successfully"
):
    """
    Create a standardized 201 Created response

    Args:
        data: Created resource data
        message: Success message

    Returns:
        Flask JSON response with 201 status code
    """
    return success_response(data=data, message=message, status_code=201)


def no_content_response():
    """
    Create a standardized 204 No Content response

    Returns:
        Flask response with 204 status code and no body
    """
    return '', 204


def error_response(
    message: str,
    error_code: str = "ERROR",
    status_code: int = 400,
    details: Optional[List[dict]] = None
):
    """
    Create a standardized error response

    Args:
        message: Error message
        error_code: Machine-readable error code
        status_code: HTTP status code
        details: Additional error details

    Returns:
        Flask JSON response with error format
    """
    response = {
        'success': False,
        'message': message,
        'error_code': error_code,
        'details': details,
        'timestamp': datetime.utcnow().isoformat() + 'Z'
    }
    return jsonify(response), status_code
