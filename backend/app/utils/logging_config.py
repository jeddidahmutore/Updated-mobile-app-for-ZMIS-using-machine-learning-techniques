"""
Structured logging configuration with request tracking
"""
import logging
import sys
import uuid
from datetime import datetime
from flask import g, request, has_request_context
from pythonjsonlogger import jsonlogger


class RequestIdFilter(logging.Filter):
    """Add request ID and user context to log records"""

    def filter(self, record):
        if has_request_context():
            record.request_id = getattr(g, 'request_id', None)
            record.user_id = getattr(g, 'user_id', None)
            record.username = getattr(g, 'username', None)
            record.path = request.path
            record.method = request.method
            record.remote_addr = request.remote_addr
        else:
            record.request_id = None
            record.user_id = None
            record.username = None
            record.path = None
            record.method = None
            record.remote_addr = None

        return True


class CustomJsonFormatter(jsonlogger.JsonFormatter):
    """Custom JSON formatter with additional fields"""

    def add_fields(self, log_record, record, message_dict):
        super(CustomJsonFormatter, self).add_fields(log_record, record, message_dict)

        # Add timestamp in ISO format
        log_record['timestamp'] = datetime.utcnow().isoformat() + 'Z'

        # Add log level
        log_record['level'] = record.levelname

        # Add logger name
        log_record['logger'] = record.name

        # Add request context if available
        if hasattr(record, 'request_id') and record.request_id:
            log_record['request_id'] = record.request_id
        if hasattr(record, 'user_id') and record.user_id:
            log_record['user_id'] = record.user_id
        if hasattr(record, 'username') and record.username:
            log_record['username'] = record.username
        if hasattr(record, 'path') and record.path:
            log_record['path'] = record.path
        if hasattr(record, 'method') and record.method:
            log_record['method'] = record.method
        if hasattr(record, 'remote_addr') and record.remote_addr:
            log_record['remote_addr'] = record.remote_addr


def setup_logging(app):
    """
    Configure structured logging for the application

    Args:
        app: Flask application instance
    """
    # Remove default Flask logger handlers
    app.logger.handlers.clear()

    # Determine log level from config
    log_level = logging.DEBUG if app.config.get('ENV') == 'development' else logging.INFO

    # Create JSON formatter
    json_formatter = CustomJsonFormatter(
        '%(timestamp)s %(level)s %(name)s %(message)s'
    )

    # Console handler with JSON formatting
    console_handler = logging.StreamHandler(sys.stdout)
    console_handler.setFormatter(json_formatter)
    console_handler.addFilter(RequestIdFilter())
    console_handler.setLevel(log_level)

    # Configure root logger
    root_logger = logging.getLogger()
    root_logger.setLevel(log_level)
    root_logger.addHandler(console_handler)

    # Configure Flask app logger
    app.logger.setLevel(log_level)
    app.logger.addHandler(console_handler)

    # Suppress noisy loggers
    logging.getLogger('werkzeug').setLevel(logging.WARNING)

    app.logger.info(
        f"Logging configured",
        extra={'log_level': logging.getLevelName(log_level)}
    )


def setup_request_logging(app):
    """
    Setup request/response logging middleware

    Args:
        app: Flask application instance
    """

    @app.before_request
    def before_request():
        """Generate request ID and log incoming request"""
        # Generate unique request ID
        g.request_id = str(uuid.uuid4())

        # Store user info if authenticated
        from flask_jwt_extended import get_jwt_identity, get_jwt
        try:
            if request.headers.get('Authorization'):
                user_id = get_jwt_identity()
                jwt_claims = get_jwt()
                g.user_id = user_id
                g.username = jwt_claims.get('username')
        except Exception:
            pass  # Not authenticated or invalid token

        # Log incoming request
        app.logger.info(
            f"Incoming request: {request.method} {request.path}",
            extra={
                'event': 'request_started',
                'query_params': dict(request.args),
                'content_length': request.content_length
            }
        )

        # Store request start time for duration calculation
        g.start_time = datetime.utcnow()

    @app.after_request
    def after_request(response):
        """Log outgoing response"""
        if hasattr(g, 'start_time'):
            duration_ms = (datetime.utcnow() - g.start_time).total_seconds() * 1000

            app.logger.info(
                f"Request completed: {request.method} {request.path} - {response.status_code}",
                extra={
                    'event': 'request_completed',
                    'status_code': response.status_code,
                    'duration_ms': round(duration_ms, 2),
                    'content_length': response.content_length
                }
            )

        # Add request ID to response headers
        if hasattr(g, 'request_id'):
            response.headers['X-Request-ID'] = g.request_id

        return response

    @app.teardown_request
    def teardown_request(exception=None):
        """Log any exceptions that occurred during request"""
        if exception:
            app.logger.error(
                f"Request failed with exception: {str(exception)}",
                extra={
                    'event': 'request_failed',
                    'exception_type': exception.__class__.__name__
                },
                exc_info=True
            )


def get_logger(name: str) -> logging.Logger:
    """
    Get a logger instance with the given name

    Args:
        name: Logger name (usually __name__)

    Returns:
        Logger instance
    """
    return logging.getLogger(name)
