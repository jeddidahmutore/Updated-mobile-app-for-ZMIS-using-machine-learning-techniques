"""
Pagination and filtering utilities
"""
from flask import request
from typing import Tuple, Dict, Any, Optional
import math


def get_pagination_params(
    default_page: int = 1,
    default_per_page: int = 20,
    max_per_page: int = 100
) -> Tuple[int, int, int]:
    """
    Extract and validate pagination parameters from request

    Args:
        default_page: Default page number
        default_per_page: Default items per page
        max_per_page: Maximum items per page

    Returns:
        Tuple of (page, per_page, offset)
    """
    try:
        page = int(request.args.get('page', default_page))
        page = max(1, page)  # Ensure page is at least 1
    except (TypeError, ValueError):
        page = default_page

    try:
        per_page = int(request.args.get('per_page', default_per_page))
        per_page = max(1, min(per_page, max_per_page))  # Clamp between 1 and max
    except (TypeError, ValueError):
        per_page = default_per_page

    offset = (page - 1) * per_page

    return page, per_page, offset


def build_pagination_sql(
    base_query: str,
    page: int,
    per_page: int
) -> str:
    """
    Add LIMIT and OFFSET to SQL query

    Args:
        base_query: Base SQL query
        page: Page number
        per_page: Items per page

    Returns:
        Query with pagination
    """
    offset = (page - 1) * per_page
    return f"{base_query} LIMIT {per_page} OFFSET {offset}"


def build_filter_conditions(
    filters: Dict[str, Any],
    allowed_fields: Optional[Dict[str, str]] = None
) -> Tuple[str, list]:
    """
    Build SQL WHERE conditions from filters

    Args:
        filters: Dictionary of filter field -> value
        allowed_fields: Dictionary mapping filter keys to column names

    Returns:
        Tuple of (WHERE clause string, parameter values list)
    """
    if not filters:
        return "", []

    conditions = []
    params = []

    for key, value in filters.items():
        if value is None:
            continue

        # Use allowed_fields mapping if provided, otherwise use key directly
        column = allowed_fields.get(key, key) if allowed_fields else key

        if isinstance(value, (list, tuple)):
            # Handle IN clause for lists
            placeholders = ', '.join(['%s'] * len(value))
            conditions.append(f"{column} IN ({placeholders})")
            params.extend(value)
        elif isinstance(value, str) and '%' in value:
            # Handle LIKE for string patterns
            conditions.append(f"{column} LIKE %s")
            params.append(value)
        else:
            # Handle exact match
            conditions.append(f"{column} = %s")
            params.append(value)

    where_clause = " AND ".join(conditions) if conditions else ""
    return where_clause, params


def build_order_by(
    sort_by: Optional[str] = None,
    order: Optional[str] = None,
    allowed_fields: Optional[list] = None,
    default_sort: str = "created_at"
) -> str:
    """
    Build SQL ORDER BY clause

    Args:
        sort_by: Field to sort by
        order: Sort order (asc/desc)
        allowed_fields: List of allowed sort fields
        default_sort: Default sort field

    Returns:
        ORDER BY clause string
    """
    # Get sort parameters from request if not provided
    if sort_by is None:
        sort_by = request.args.get('sort_by', default_sort)
    if order is None:
        order = request.args.get('order', 'desc')

    # Validate sort field
    if allowed_fields and sort_by not in allowed_fields:
        sort_by = default_sort

    # Validate order direction
    order = order.lower()
    if order not in ['asc', 'desc']:
        order = 'desc'

    return f"ORDER BY {sort_by} {order.upper()}"


def calculate_total_pages(total_items: int, per_page: int) -> int:
    """
    Calculate total number of pages

    Args:
        total_items: Total number of items
        per_page: Items per page

    Returns:
        Total number of pages
    """
    return math.ceil(total_items / per_page) if per_page > 0 else 0


def get_search_param(param_name: str = 'search') -> Optional[str]:
    """
    Get search parameter from request

    Args:
        param_name: Name of search parameter

    Returns:
        Search string with wildcards or None
    """
    search = request.args.get(param_name)
    if search and search.strip():
        # Add wildcards for LIKE query
        return f"%{search.strip()}%"
    return None


class QueryBuilder:
    """Helper class for building complex SQL queries with filters and pagination"""

    def __init__(self, base_query: str):
        """
        Initialize query builder

        Args:
            base_query: Base SELECT query (without WHERE, ORDER BY, LIMIT)
        """
        self.base_query = base_query
        self.where_conditions = []
        self.params = []
        self.order_by_clause = ""
        self.limit_clause = ""

    def add_filter(self, column: str, value: Any, operator: str = '='):
        """
        Add a filter condition

        Args:
            column: Column name
            value: Filter value
            operator: SQL operator (=, >, <, >=, <=, LIKE, IN)
        """
        if value is None:
            return self

        if operator.upper() == 'IN' and isinstance(value, (list, tuple)):
            placeholders = ', '.join(['%s'] * len(value))
            self.where_conditions.append(f"{column} IN ({placeholders})")
            self.params.extend(value)
        elif operator.upper() == 'LIKE':
            self.where_conditions.append(f"{column} LIKE %s")
            self.params.append(f"%{value}%")
        else:
            self.where_conditions.append(f"{column} {operator} %s")
            self.params.append(value)

        return self

    def add_date_range(
        self,
        column: str,
        start_date: Optional[Any] = None,
        end_date: Optional[Any] = None
    ):
        """
        Add date range filter

        Args:
            column: Date column name
            start_date: Start date (inclusive)
            end_date: End date (inclusive)
        """
        if start_date:
            self.where_conditions.append(f"{column} >= %s")
            self.params.append(start_date)

        if end_date:
            self.where_conditions.append(f"{column} <= %s")
            self.params.append(end_date)

        return self

    def set_order_by(self, column: str, order: str = 'DESC'):
        """
        Set ORDER BY clause

        Args:
            column: Column to sort by
            order: ASC or DESC
        """
        order = order.upper()
        if order not in ['ASC', 'DESC']:
            order = 'DESC'
        self.order_by_clause = f"ORDER BY {column} {order}"
        return self

    def set_pagination(self, page: int, per_page: int):
        """
        Set pagination

        Args:
            page: Page number
            per_page: Items per page
        """
        offset = (page - 1) * per_page
        self.limit_clause = f"LIMIT {per_page} OFFSET {offset}"
        return self

    def build(self) -> Tuple[str, list]:
        """
        Build final query

        Returns:
            Tuple of (query string, parameters list)
        """
        query_parts = [self.base_query]

        if self.where_conditions:
            query_parts.append("WHERE " + " AND ".join(self.where_conditions))

        if self.order_by_clause:
            query_parts.append(self.order_by_clause)

        if self.limit_clause:
            query_parts.append(self.limit_clause)

        return " ".join(query_parts), self.params

    def build_count_query(self) -> Tuple[str, list]:
        """
        Build count query for pagination

        Returns:
            Tuple of (count query string, parameters list)
        """
        # Extract FROM clause from base query
        from_part = self.base_query.split('FROM', 1)[1] if 'FROM' in self.base_query.upper() else self.base_query

        query_parts = [f"SELECT COUNT(*) FROM {from_part}"]

        if self.where_conditions:
            query_parts.append("WHERE " + " AND ".join(self.where_conditions))

        return " ".join(query_parts), self.params
