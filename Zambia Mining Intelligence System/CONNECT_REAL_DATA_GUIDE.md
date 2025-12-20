# Connecting Real Data to Analytics Graphs

## Current Status
All graphs in `analytics_reports_screen.dart` currently use **hardcoded sample data** for demonstration purposes.

## How to Connect Real Backend Data

### Step 1: Create Backend API Endpoints

Add these endpoints to your Flask backend:

#### File: `backend/app/routes/analytics_routes.py`

```python
from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required
from datetime import datetime
from app.models import ProductionReport, Company
from app.utils.responses import success_response, error_response

analytics_bp = Blueprint('analytics', __name__, url_prefix='/api/analytics')

@analytics_bp.route('/royalties', methods=['GET'])
@jwt_required()
def get_royalties():
    """Get royalties analytics data"""
    period = request.args.get('period', 'monthly')
    year = int(request.args.get('year', datetime.now().year))

    # Query database for royalties
    # This is an example - adjust based on your database schema

    if period == 'monthly':
        # Get monthly data for the specified year
        monthly_data = db.session.query(
            func.strftime('%m', ProductionReport.report_date).label('month'),
            func.sum(ProductionReport.royalty_due).label('total')
        ).filter(
            func.strftime('%Y', ProductionReport.report_date) == str(year)
        ).group_by('month').all()

        trend_data = [
            {'month': calendar.month_abbr[int(m)], 'amount': float(total)}
            for m, total in monthly_data
        ]
    else:
        # Get yearly data
        yearly_data = db.session.query(
            func.strftime('%Y', ProductionReport.report_date).label('year'),
            func.sum(ProductionReport.royalty_due).label('total')
        ).group_by('year').all()

        trend_data = [
            {'year': y, 'amount': float(total)}
            for y, total in yearly_data
        ]

    # Royalties by mineral type
    by_mineral = db.session.query(
        ProductionReport.mineral_type,
        func.sum(ProductionReport.royalty_due).label('total')
    ).filter(
        func.strftime('%Y', ProductionReport.report_date) == str(year)
    ).group_by(ProductionReport.mineral_type).all()

    mineral_data = [
        {'mineral': mineral, 'amount': float(total)}
        for mineral, total in by_mineral
    ]

    # Royalties by company
    by_company = db.session.query(
        Company.name,
        func.sum(ProductionReport.royalty_due).label('total')
    ).join(ProductionReport).filter(
        func.strftime('%Y', ProductionReport.report_date) == str(year)
    ).group_by(Company.name).order_by(func.sum(ProductionReport.royalty_due).desc()).limit(5).all()

    company_data = [
        {'company': name, 'amount': float(total)}
        for name, total in by_company
    ]

    return success_response(data={
        'trend': trend_data,
        'by_mineral': mineral_data,
        'by_company': company_data,
        'total': sum(item['amount'] for item in trend_data),
        'this_month': trend_data[-1]['amount'] if trend_data else 0
    })


@analytics_bp.route('/revenue', methods=['GET'])
@jwt_required()
def get_revenue():
    """Get revenue analytics data"""
    period = request.args.get('period', 'monthly')
    year = int(request.args.get('year', datetime.now().year))

    # Similar to royalties - query total_value instead of royalty_due
    # Add your implementation here

    return success_response(data={
        'trend': [],
        'by_mineral': [],
        'total': 0,
        'projected': 0
    })


@analytics_bp.route('/fraud-stats', methods=['GET'])
@jwt_required()
def get_fraud_stats():
    """Get fraud detection statistics"""
    period = request.args.get('period', 'monthly')
    year = int(request.args.get('year', datetime.now().year))

    # Query your fraud detection results
    # This depends on how you store fraud analysis data

    return success_response(data={
        'high_risk_count': 3,
        'trend': [],
        'by_company': [],
        'risk_distribution': {
            'high': 28,
            'medium': 45,
            'low': 87,
            'clean': 340
        }
    })
```

Don't forget to register the blueprint in `backend/app/__init__.py`:

```python
from app.routes.analytics_routes import analytics_bp

def create_app():
    app = Flask(__name__)
    # ... other config

    app.register_blueprint(analytics_bp)

    return app
```

---

### Step 2: Update AnalyticsProvider

#### File: `lib/providers/analytics_provider.dart`

Add these methods to your AnalyticsProvider:

```dart
import 'package:dio/dio.dart';
import '../utils/api_client.dart';
import '../utils/logger.dart';

class AnalyticsProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  // Data storage
  Map<String, dynamic>? _royaltiesData;
  Map<String, dynamic>? _revenueData;
  Map<String, dynamic>? _fraudData;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  Map<String, dynamic>? get royaltiesData => _royaltiesData;
  Map<String, dynamic>? get revenueData => _revenueData;
  Map<String, dynamic>? get fraudData => _fraudData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Fetch royalties data from backend
  Future<void> fetchRoyaltiesData(String period, String year) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.get(
        '/analytics/royalties',
        queryParameters: {
          'period': period,
          'year': year,
        },
      );

      if (response.statusCode == 200) {
        _royaltiesData = response.data['data'];
        AppLogger.info('Royalties data fetched successfully');
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data['message'] ?? 'Failed to fetch royalties data';
      AppLogger.error('Error fetching royalties data', e);
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      AppLogger.error('Unexpected error fetching royalties data', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch revenue data from backend
  Future<void> fetchRevenueData(String period, String year) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.get(
        '/analytics/revenue',
        queryParameters: {
          'period': period,
          'year': year,
        },
      );

      if (response.statusCode == 200) {
        _revenueData = response.data['data'];
        AppLogger.info('Revenue data fetched successfully');
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data['message'] ?? 'Failed to fetch revenue data';
      AppLogger.error('Error fetching revenue data', e);
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      AppLogger.error('Unexpected error fetching revenue data', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch fraud statistics from backend
  Future<void> fetchFraudData(String period, String year) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiClient.get(
        '/analytics/fraud-stats',
        queryParameters: {
          'period': period,
          'year': year,
        },
      );

      if (response.statusCode == 200) {
        _fraudData = response.data['data'];
        AppLogger.info('Fraud data fetched successfully');
      }
    } on DioException catch (e) {
      _errorMessage = e.response?.data['message'] ?? 'Failed to fetch fraud data';
      AppLogger.error('Error fetching fraud data', e);
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      AppLogger.error('Unexpected error fetching fraud data', e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch all analytics data at once
  Future<void> fetchAllAnalyticsData(String period, String year) async {
    await Future.wait([
      fetchRoyaltiesData(period, year),
      fetchRevenueData(period, year),
      fetchFraudData(period, year),
    ]);
  }

  /// Clear all data
  void clearData() {
    _royaltiesData = null;
    _revenueData = null;
    _fraudData = null;
    _errorMessage = null;
    notifyListeners();
  }
}
```

---

### Step 3: Update Analytics Screen

#### File: `lib/screens/analytics/analytics_reports_screen.dart`

Replace the hardcoded chart methods with dynamic data:

```dart
// BEFORE (Hardcoded):
Widget _buildRoyaltiesLineChart() {
  final dataPoints = [
    LineChartDataPoint(label: 'Jan', value: 120000, seriesName: 'Actual'),
    LineChartDataPoint(label: 'Feb', value: 145000, seriesName: 'Actual'),
    // ... hardcoded data
  ];

  return RevenueLineChart(data: dataPoints, title: 'Monthly Royalties (USD)');
}

// AFTER (Dynamic):
Widget _buildRoyaltiesLineChart() {
  final provider = context.watch<AnalyticsProvider>();
  final royaltiesData = provider.royaltiesData;

  // If no data, show placeholder or loading
  if (royaltiesData == null) {
    return Card(
      child: Container(
        height: 300,
        child: Center(child: Text('No data available')),
      ),
    );
  }

  // Convert backend data to chart format
  final trendData = royaltiesData['trend'] as List;
  final dataPoints = trendData.map((item) {
    return LineChartDataPoint(
      label: item['month'] ?? item['year']?.toString() ?? '',
      value: (item['amount'] as num).toDouble(),
      seriesName: 'Actual',
    );
  }).toList();

  return RevenueLineChart(
    data: dataPoints,
    title: 'Monthly Royalties (USD)',
    height: 300,
  );
}
```

Update the data loading method:

```dart
Future<void> _loadAnalyticsData() async {
  final provider = context.read<AnalyticsProvider>();
  await provider.fetchAllAnalyticsData(_selectedPeriod, _selectedYear);
}

// Update when period or year changes:
void _onPeriodChanged(String newPeriod) {
  setState(() => _selectedPeriod = newPeriod);
  _loadAnalyticsData(); // Reload data
}

void _onYearChanged(String newYear) {
  setState(() => _selectedYear = newYear);
  _loadAnalyticsData(); // Reload data
}
```

---

### Step 4: Update Summary Cards

```dart
Widget _buildRoyaltySummaryCards() {
  final provider = context.watch<AnalyticsProvider>();
  final royaltiesData = provider.royaltiesData;

  final total = royaltiesData?['total'] ?? 0.0;
  final thisMonth = royaltiesData?['this_month'] ?? 0.0;

  return Row(
    children: [
      Expanded(
        child: _buildSummaryCard(
          'Total Royalties',
          _formatCurrency(total),
          Icons.attach_money,
          AppColors.success,
          '+12.5%', // Calculate from data if needed
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _buildSummaryCard(
          'This Month',
          _formatCurrency(thisMonth),
          Icons.calendar_month,
          AppColors.primary,
          '+8.2%', // Calculate from data if needed
        ),
      ),
    ],
  );
}

String _formatCurrency(double value) {
  if (value >= 1000000) {
    return '\$${(value / 1000000).toStringAsFixed(1)}M';
  } else if (value >= 1000) {
    return '\$${(value / 1000).toStringAsFixed(0)}K';
  }
  return '\$${value.toStringAsFixed(0)}';
}
```

---

## Quick Reference: Data Flow

```
┌─────────────────┐
│  User Action    │
│ (Select Period) │
└────────┬────────┘
         │
         ▼
┌─────────────────────┐
│ Analytics Screen    │
│ _loadAnalyticsData()│
└────────┬────────────┘
         │
         ▼
┌──────────────────────┐
│ AnalyticsProvider    │
│ fetchRoyaltiesData() │
└────────┬─────────────┘
         │
         ▼
┌──────────────────────┐
│    API Client        │
│ GET /analytics/...   │
└────────┬─────────────┘
         │
         ▼
┌──────────────────────┐
│  Flask Backend       │
│  Query Database      │
└────────┬─────────────┘
         │
         ▼
┌──────────────────────┐
│   JSON Response      │
│   { data: {...} }    │
└────────┬─────────────┘
         │
         ▼
┌──────────────────────┐
│  Provider Updates    │
│  notifyListeners()   │
└────────┬─────────────┘
         │
         ▼
┌──────────────────────┐
│  UI Rebuilds         │
│  Charts Show Data    │
└──────────────────────┘
```

---

## Testing with Real Data

1. **Create the backend endpoints** in Flask
2. **Test endpoints** using Postman or curl:
   ```bash
   curl -H "Authorization: Bearer YOUR_TOKEN" \
        http://localhost:5000/api/analytics/royalties?period=monthly&year=2024
   ```
3. **Update the provider** with fetch methods
4. **Modify chart methods** to use provider data
5. **Run the app** and test!

---

## Fallback Strategy

While developing, you can keep sample data as fallback:

```dart
Widget _buildRoyaltiesLineChart() {
  final provider = context.watch<AnalyticsProvider>();
  final royaltiesData = provider.royaltiesData;

  List<LineChartDataPoint> dataPoints;

  if (royaltiesData != null && royaltiesData['trend'] != null) {
    // Use real data
    dataPoints = (royaltiesData['trend'] as List).map((item) {
      return LineChartDataPoint(/* ... */);
    }).toList();
  } else {
    // Fallback to sample data
    dataPoints = [
      LineChartDataPoint(label: 'Jan', value: 120000, seriesName: 'Actual'),
      LineChartDataPoint(label: 'Feb', value: 145000, seriesName: 'Actual'),
      // ... sample data
    ];
  }

  return RevenueLineChart(data: dataPoints, title: 'Monthly Royalties (USD)');
}
```

This way, graphs work even if backend data isn't available yet!

---

## Summary

- ✅ Current: Hardcoded sample data (good for testing UI)
- 🔄 Next: Connect to backend API for real data
- 📊 Future: Add caching, error handling, and data refresh

The hardcoded data serves as a perfect template showing what the backend should return!
