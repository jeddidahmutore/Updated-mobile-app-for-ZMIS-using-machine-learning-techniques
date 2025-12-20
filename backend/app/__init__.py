from flask import Flask, jsonify
from flask_cors import CORS
from flask_jwt_extended import JWTManager
from flasgger import Swagger
from datetime import timedelta
import os
from config.database import init_db
from app.utils.error_handlers import register_error_handlers
from app.utils.logging_config import setup_logging, setup_request_logging
from app.swagger_config import swagger_config, swagger_template


def create_app():
    app = Flask(__name__)

    # Configuration
    app.config['ENV'] = os.getenv('FLASK_ENV', 'development')

    # JWT Configuration - SECURE: Load from environment
    jwt_secret = os.getenv('JWT_SECRET_KEY')
    if not jwt_secret:
        if app.config['ENV'] == 'production':
            raise ValueError("JWT_SECRET_KEY must be set in production environment")
        # Only use default in development
        jwt_secret = 'zmis-dev-secret-key-NOT-FOR-PRODUCTION'
        app.logger.warning("Using default JWT secret key - NOT SAFE FOR PRODUCTION")

    app.config['JWT_SECRET_KEY'] = jwt_secret

    # Token expiration - SECURE: Set proper expiration
    token_expires = os.getenv('JWT_ACCESS_TOKEN_EXPIRES', '86400')  # Default 24 hours
    try:
        app.config['JWT_ACCESS_TOKEN_EXPIRES'] = timedelta(seconds=int(token_expires))
    except ValueError:
        app.config['JWT_ACCESS_TOKEN_EXPIRES'] = timedelta(hours=24)

    # Additional JWT settings
    app.config['JWT_TOKEN_LOCATION'] = ['headers']
    app.config['JWT_HEADER_NAME'] = 'Authorization'
    app.config['JWT_HEADER_TYPE'] = 'Bearer'

    # CORS Configuration
    cors_origins = os.getenv('CORS_ORIGINS', '*')
    CORS(app, origins=cors_origins.split(','))

    # Initialize structured logging
    setup_logging(app)
    setup_request_logging(app)

    # Initialize extensions
    jwt = JWTManager(app)

    # Initialize Swagger/OpenAPI documentation
    Swagger(app, config=swagger_config, template=swagger_template)

    # Register error handlers
    register_error_handlers(app)

    # JWT error handlers
    @jwt.invalid_token_loader
    def invalid_token_callback(error_string):
        return jsonify({
            'success': False,
            'message': 'Invalid token',
            'error_code': 'INVALID_TOKEN',
            'details': None
        }), 401

    @jwt.unauthorized_loader
    def unauthorized_callback(error_string):
        return jsonify({
            'success': False,
            'message': 'Missing authorization token',
            'error_code': 'MISSING_TOKEN',
            'details': None
        }), 401

    @jwt.expired_token_loader
    def expired_token_callback(jwt_header, jwt_data):
        return jsonify({
            'success': False,
            'message': 'Token has expired',
            'error_code': 'EXPIRED_TOKEN',
            'details': None
        }), 401

    @jwt.revoked_token_loader
    def revoked_token_callback(jwt_header, jwt_data):
        return jsonify({
            'success': False,
            'message': 'Token has been revoked',
            'error_code': 'REVOKED_TOKEN',
            'details': None
        }), 401

    # Initialize database
    init_db()

    # Register blueprints
    from app.routes.auth_routes import auth_bp
    from app.routes.mining_routes import mining_bp
    from app.routes.ml_routes import ml_bp
    from app.routes.forecast_routes import forecast_bp
    from app.routes.analytics_routes import analytics_bp

    app.register_blueprint(auth_bp, url_prefix='/api/auth')
    app.register_blueprint(mining_bp, url_prefix='/api/mining')
    app.register_blueprint(ml_bp, url_prefix='/api/ml')
    app.register_blueprint(forecast_bp, url_prefix='/api/forecast')
    app.register_blueprint(analytics_bp, url_prefix='/api/analytics')

    @app.route('/health')
    def health_check():
        """Health check endpoint with enhanced information"""
        from datetime import datetime

        # Check database connection
        try:
            from config.database import get_db_connection
            with get_db_connection() as conn:
                with conn.cursor() as cur:
                    cur.execute("SELECT 1")
                    db_status = "connected"
        except Exception as e:
            db_status = f"error: {str(e)}"

        return jsonify({
            'status': 'healthy',
            'timestamp': datetime.utcnow().isoformat() + 'Z',
            'version': '1.0.0',
            'service': 'ZMIS Backend',
            'database': db_status,
            'environment': app.config['ENV']
        }), 200

    app.logger.info("Application initialized successfully")

    return app
