"""
Mining companies and production report schemas
"""
from typing import Optional
from pydantic import BaseModel, EmailStr, Field, field_validator
from datetime import datetime, date
from decimal import Decimal


class CompanyCreateSchema(BaseModel):
    """Company creation request schema"""
    name: str = Field(..., min_length=2, max_length=200, description="Company name")
    registration_number: str = Field(..., min_length=3, max_length=100, description="Unique registration number")
    contact_email: EmailStr = Field(..., description="Company contact email")
    contact_phone: str = Field(..., min_length=10, max_length=20, description="Company phone number")
    address: str = Field(..., min_length=5, max_length=500, description="Company address")
    status: Optional[str] = Field(default="active", description="Company status: active or inactive")

    @field_validator('status')
    @classmethod
    def validate_status(cls, v):
        """Validate status is one of allowed values"""
        if v not in ['active', 'inactive']:
            raise ValueError('Status must be either "active" or "inactive"')
        return v

    class Config:
        json_schema_extra = {
            "example": {
                "name": "Konkola Copper Mines",
                "registration_number": "REG-2024-001",
                "contact_email": "info@kcm.com.zm",
                "contact_phone": "+260211234567",
                "address": "Chingola, Copperbelt Province, Zambia",
                "status": "active"
            }
        }


class CompanySchema(BaseModel):
    """Company response schema"""
    id: int = Field(..., description="Company ID")
    name: str = Field(..., description="Company name")
    registration_number: str = Field(..., description="Registration number")
    contact_email: EmailStr = Field(..., description="Contact email")
    contact_phone: str = Field(..., description="Contact phone")
    address: str = Field(..., description="Company address")
    status: str = Field(..., description="Company status")
    created_at: datetime = Field(..., description="Registration timestamp")

    class Config:
        from_attributes = True
        json_schema_extra = {
            "example": {
                "id": 1,
                "name": "Konkola Copper Mines",
                "registration_number": "REG-2024-001",
                "contact_email": "info@kcm.com.zm",
                "contact_phone": "+260211234567",
                "address": "Chingola, Copperbelt Province, Zambia",
                "status": "active",
                "created_at": "2025-01-01T10:00:00Z"
            }
        }


class ProductionReportFilterSchema(BaseModel):
    """Production report filter parameters"""
    company_id: Optional[int] = Field(None, description="Filter by company ID", ge=1)
    start_date: Optional[date] = Field(None, description="Filter from date (YYYY-MM-DD)")
    end_date: Optional[date] = Field(None, description="Filter to date (YYYY-MM-DD)")
    mineral_type: Optional[str] = Field(None, description="Filter by mineral type")
    status: Optional[str] = Field(None, description="Filter by report status")
    page: int = Field(default=1, description="Page number", ge=1)
    per_page: int = Field(default=20, description="Items per page", ge=1, le=100)

    @field_validator('end_date')
    @classmethod
    def validate_date_range(cls, v, info):
        """Validate end_date is after start_date"""
        if v and info.data.get('start_date') and v < info.data['start_date']:
            raise ValueError('end_date must be after start_date')
        return v

    class Config:
        json_schema_extra = {
            "example": {
                "company_id": 1,
                "start_date": "2025-01-01",
                "end_date": "2025-01-31",
                "mineral_type": "copper",
                "status": "approved",
                "page": 1,
                "per_page": 20
            }
        }


class ProductionReportCreateSchema(BaseModel):
    """Production report creation schema"""
    company_id: int = Field(..., description="Company ID", ge=1)
    license_id: int = Field(..., description="License ID", ge=1)
    report_date: date = Field(..., description="Report date (YYYY-MM-DD)")
    mineral_type: str = Field(..., min_length=2, max_length=50, description="Type of mineral")
    quantity_produced: float = Field(..., description="Quantity produced", gt=0)
    unit: str = Field(..., description="Unit of measurement (e.g., tonnes, kg)")
    market_price: float = Field(..., description="Market price per unit", gt=0)

    @field_validator('mineral_type')
    @classmethod
    def validate_mineral_type(cls, v):
        """Validate and normalize mineral type"""
        allowed_minerals = ['copper', 'cobalt', 'gold', 'emerald', 'manganese', 'zinc']
        v_lower = v.lower()
        if v_lower not in allowed_minerals:
            raise ValueError(f'Mineral type must be one of: {", ".join(allowed_minerals)}')
        return v_lower

    @field_validator('unit')
    @classmethod
    def validate_unit(cls, v):
        """Validate unit of measurement"""
        allowed_units = ['tonnes', 'kg', 'grams', 'carats', 'ounces']
        v_lower = v.lower()
        if v_lower not in allowed_units:
            raise ValueError(f'Unit must be one of: {", ".join(allowed_units)}')
        return v_lower

    @field_validator('report_date')
    @classmethod
    def validate_report_date(cls, v):
        """Validate report date is not in the future"""
        if v > date.today():
            raise ValueError('Report date cannot be in the future')
        return v

    class Config:
        json_schema_extra = {
            "example": {
                "company_id": 1,
                "license_id": 1,
                "report_date": "2025-01-15",
                "mineral_type": "copper",
                "quantity_produced": 5000.0,
                "unit": "tonnes",
                "market_price": 8500.00
            }
        }


class ProductionReportSchema(BaseModel):
    """Production report response schema"""
    id: int = Field(..., description="Report ID")
    company_id: int = Field(..., description="Company ID")
    license_id: int = Field(..., description="License ID")
    report_date: date = Field(..., description="Report date")
    mineral_type: str = Field(..., description="Mineral type")
    quantity_produced: float = Field(..., description="Quantity produced")
    unit: str = Field(..., description="Unit of measurement")
    market_price: float = Field(..., description="Market price per unit")
    total_value: float = Field(..., description="Total value (auto-calculated)")
    royalty_due: float = Field(..., description="Royalty due (6% of total value)")
    royalty_paid: Optional[float] = Field(None, description="Royalty amount paid")
    status: str = Field(..., description="Report status")
    submitted_by: int = Field(..., description="User ID who submitted the report")
    created_at: datetime = Field(..., description="Submission timestamp")

    class Config:
        from_attributes = True
        json_schema_extra = {
            "example": {
                "id": 1,
                "company_id": 1,
                "license_id": 1,
                "report_date": "2025-01-15",
                "mineral_type": "copper",
                "quantity_produced": 5000.0,
                "unit": "tonnes",
                "market_price": 8500.00,
                "total_value": 42500000.00,
                "royalty_due": 2550000.00,
                "royalty_paid": 2550000.00,
                "status": "approved",
                "submitted_by": 1,
                "created_at": "2025-01-15T14:30:00Z"
            }
        }
