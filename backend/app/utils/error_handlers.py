"""
Error handlers for Flask application
"""
from flask import jsonify
from werkzeug.exceptions import HTTPException
from pydantic import ValidationError as PydanticValidationError
from datetime import datetime
import traceback
import logging

from .exceptions import APIException

logger = logging.getLogger(__name__)


def register_error_handlers(app):
    """Register all error handlers with the Flask app"""

    @app.errorhandler(APIException)
    def handle_api_exception(error):
        """Handle custom API exceptions"""
        logger.warning(f"API Exception: {error.message}", extra={
            'error_code': error.error_code,
            'status_code': error.status_code
        })

        response = {
            'success': False,
            'message': error.message,
            'error_code': error.error_code,
            'details': error.details,
            'timestamp': datetime.utcnow().isoformat() + 'Z'
        }
        return jsonify(response), error.status_code

    @app.errorhandler(PydanticValidationError)
    def handle_pydantic_validation_error(error):
        """Handle Pydantic validation errors"""
        logger.warning(f"Pydantic Validation Error: {str(error)}")

        # Format Pydantic errors into our standard format
        details = []
        for err in error.errors():
            field = '.'.join(str(loc) for loc in err['loc'])
            details.append({
                'field': field,
                'message': err['msg'],
                'code': err['type'].upper()
            })

        response = {
            'success': False,
            'message': 'Validation error',
            'error_code': 'VALIDATION_ERROR',
            'details': details,
            'timestamp': datetime.utcnow().isoformat() + 'Z'
        }
        return jsonify(response), 400

    @app.errorhandler(HTTPException)
    def handle_http_exception(error):
        """Handle standard HTTP exceptions"""
        logger.warning(f"HTTP Exception: {error.description}", extra={
            'status_code': error.code
        })

        response = {
            'success': False,
            'message': error.description or 'An HTTP error occurred',
            'error_code': error.name.upper().replace(' ', '_'),
            'details': None,
            'timestamp': datetime.utcnow().isoformat() + 'Z'
        }
        return jsonify(response), error.code

    @app.errorhandler(404)
    def handle_not_found(error):
        """Handle 404 errors"""
        response = {
            'success': False,
            'message': 'Endpoint not found',
            'error_code': 'NOT_FOUND',
            'details': None,
            'timestamp': datetime.utcnow().isoformat() + 'Z'
        }
        return jsonify(response), 404

    @app.errorhandler(405)
    def handle_method_not_allowed(error):
        """Handle 405 errors"""
        response = {
            'success': False,
            'message': 'Method not allowed for this endpoint',
            'error_code': 'METHOD_NOT_ALLOWED',
            'details': None,
            'timestamp': datetime.utcnow().isoformat() + 'Z'
        }
        return jsonify(response), 405

    @app.errorhandler(500)
    def handle_internal_error(error):
        """Handle 500 errors"""
        logger.error(f"Internal Server Error: {str(error)}", exc_info=True)

        # In production, don't expose internal error details
        if app.config.get('ENV') == 'production':
            message = 'An internal server error occurred'
            details = None
        else:
            message = str(error)
            details = [{
                'traceback': traceback.format_exc()
            }]

        response = {
            'success': False,
            'message': message,
            'error_code': 'INTERNAL_SERVER_ERROR',
            'details': details,
            'timestamp': datetime.utcnow().isoformat() + 'Z'
        }
        return jsonify(response), 500

    @app.errorhandler(Exception)
    def handle_unexpected_error(error):
        """Handle all unexpected errors"""
        logger.error(f"Unexpected Error: {str(error)}", exc_info=True)

        # In production, don't expose internal error details
        if app.config.get('ENV') == 'production':
            message = 'An unexpected error occurred'
            details = None
        else:
            message = str(error)
            details = [{
                'type': error.__class__.__name__,
                'traceback': traceback.format_exc()
            }]

        response = {
            'success': False,
            'message': message,
            'error_code': 'UNEXPECTED_ERROR',
            'details': details,
            'timestamp': datetime.utcnow().isoformat() + 'Z'
        }
        return jsonify(response), 500
