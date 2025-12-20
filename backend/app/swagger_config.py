"""
Swagger/OpenAPI documentation configuration
"""

swagger_config = {
    "headers": [],
    "specs": [
        {
            "endpoint": 'apispec',
            "route": '/apispec.json',
            "rule_filter": lambda rule: True,
            "model_filter": lambda tag: True,
        }
    ],
    "static_url_path": "/flasgger_static",
    "swagger_ui": True,
    "specs_route": "/api-docs"
}

swagger_template = {
    "swagger": "2.0",
    "info": {
        "title": "ZMIS API - Zambia Mining Intelligence System",
        "description": """
# Zambia Mining Intelligence System API

A comprehensive backend system for managing mining operations, production tracking, and revenue analytics in Zambia.

## Features
- **Authentication & Authorization**: JWT-based security with role-based access control
- **Mining Company Management**: Track companies, licenses, and production reports
- **ML-Powered Analytics**: Revenue predictions and fraud detection
- **Geospatial Support**: PostGIS integration for location-based queries
- **Real-time Monitoring**: Production tracking and compliance monitoring

## Authentication
Most endpoints require a JWT token. Include it in the Authorization header:
```
Authorization: Bearer <your_token>
```

## Roles
- **admin**: Full system access
- **regulator**: Government regulatory access
- **analyst**: Data analysis access
- **inspector**: Field inspection access

## Response Format
All responses follow a standardized format:

### Success Response
```json
{
  "success": true,
  "message": "Operation successful",
  "data": { ... },
  "timestamp": "2025-01-15T10:30:00Z"
}
```

### Error Response
```json
{
  "success": false,
  "message": "Error description",
  "error_code": "ERROR_CODE",
  "details": [ ... ],
  "timestamp": "2025-01-15T10:30:00Z"
}
```

### Paginated Response
```json
{
  "success": true,
  "message": "Data retrieved successfully",
  "data": [ ... ],
  "pagination": {
    "page": 1,
    "per_page": 20,
    "total_items": 100,
    "total_pages": 5,
    "has_next": true,
    "has_prev": false
  },
  "timestamp": "2025-01-15T10:30:00Z"
}
```
        """,
        "version": "1.0.0",
        "termsOfService": "",
        "contact": {
            "name": "ZMIS Support",
            "email": "support@zmis.gov.zm"
        },
        "license": {
            "name": "Proprietary",
        }
    },
    "host": "localhost:5000",
    "basePath": "/",
    "schemes": [
        "http",
        "https"
    ],
    "securityDefinitions": {
        "Bearer": {
            "type": "apiKey",
            "name": "Authorization",
            "in": "header",
            "description": "JWT Authorization header using the Bearer scheme. Example: \"Bearer {token}\""
        }
    },
    "tags": [
        {
            "name": "Authentication",
            "description": "User authentication and profile management"
        },
        {
            "name": "Mining Companies",
            "description": "Mining company registration and management"
        },
        {
            "name": "Production Reports",
            "description": "Production reporting and tracking"
        },
        {
            "name": "Machine Learning",
            "description": "Revenue predictions and fraud detection"
        },
        {
            "name": "Health",
            "description": "System health and monitoring"
        }
    ],
    "definitions": {
        "ApiResponse": {
            "type": "object",
            "properties": {
                "success": {
                    "type": "boolean",
                    "description": "Whether the request was successful"
                },
                "message": {
                    "type": "string",
                    "description": "Human-readable message"
                },
                "data": {
                    "type": "object",
                    "description": "Response data payload"
                },
                "timestamp": {
                    "type": "string",
                    "format": "date-time",
                    "description": "Response timestamp"
                }
            }
        },
        "ErrorResponse": {
            "type": "object",
            "properties": {
                "success": {
                    "type": "boolean",
                    "example": False
                },
                "message": {
                    "type": "string",
                    "description": "Error message"
                },
                "error_code": {
                    "type": "string",
                    "description": "Machine-readable error code"
                },
                "details": {
                    "type": "array",
                    "items": {
                        "type": "object"
                    },
                    "description": "Detailed error information"
                },
                "timestamp": {
                    "type": "string",
                    "format": "date-time"
                }
            }
        },
        "PaginationMeta": {
            "type": "object",
            "properties": {
                "page": {
                    "type": "integer",
                    "description": "Current page number"
                },
                "per_page": {
                    "type": "integer",
                    "description": "Items per page"
                },
                "total_items": {
                    "type": "integer",
                    "description": "Total number of items"
                },
                "total_pages": {
                    "type": "integer",
                    "description": "Total number of pages"
                },
                "has_next": {
                    "type": "boolean",
                    "description": "Whether there is a next page"
                },
                "has_prev": {
                    "type": "boolean",
                    "description": "Whether there is a previous page"
                }
            }
        },
        "UserProfile": {
            "type": "object",
            "properties": {
                "id": {"type": "integer"},
                "username": {"type": "string"},
                "email": {"type": "string", "format": "email"},
                "role": {"type": "string", "enum": ["admin", "regulator", "analyst", "inspector"]},
                "is_active": {"type": "boolean"},
                "created_at": {"type": "string", "format": "date-time"}
            }
        },
        "Company": {
            "type": "object",
            "properties": {
                "id": {"type": "integer"},
                "name": {"type": "string"},
                "registration_number": {"type": "string"},
                "contact_email": {"type": "string", "format": "email"},
                "contact_phone": {"type": "string"},
                "address": {"type": "string"},
                "status": {"type": "string", "enum": ["active", "inactive"]},
                "created_at": {"type": "string", "format": "date-time"}
            }
        },
        "ProductionReport": {
            "type": "object",
            "properties": {
                "id": {"type": "integer"},
                "company_id": {"type": "integer"},
                "license_id": {"type": "integer"},
                "report_date": {"type": "string", "format": "date"},
                "mineral_type": {"type": "string"},
                "quantity_produced": {"type": "number"},
                "unit": {"type": "string"},
                "market_price": {"type": "number"},
                "total_value": {"type": "number"},
                "royalty_due": {"type": "number"},
                "royalty_paid": {"type": "number"},
                "status": {"type": "string"},
                "submitted_by": {"type": "integer"},
                "created_at": {"type": "string", "format": "date-time"}
            }
        }
    }
}
