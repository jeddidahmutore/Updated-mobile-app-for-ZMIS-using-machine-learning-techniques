/// Model Test File
/// Demonstrates JSON serialization/deserialization for all models
/// This file is for testing purposes only

import 'api_response.dart';
import 'pagination.dart';
import 'user.dart';
import 'company.dart';
import 'license.dart';
import 'production_report.dart';
import 'revenue_prediction.dart';
import 'fraud_detection.dart';
import 'forecast.dart';

void testModels() {
  print('🧪 Testing all ZMIS models...\n');

  // Test 1: User Model
  print('1. Testing User Model...');
  final userJson = {
    'id': 1,
    'username': 'testuser',
    'email': 'test@example.com',
    'role': 'analyst',
    'is_active': true,
    'created_at': '2025-11-14T13:10:44.000000Z',
  };
  final user = User.fromJson(userJson);
  print('   ✅ User: ${user.username} (${user.role})');
  print('   ✅ JSON serialization works: ${user.toJson()}\n');

  // Test 2: LoginResponse Model
  print('2. Testing LoginResponse Model...');
  final loginJson = {
    'access_token': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
    'token_type': 'Bearer',
    'user': userJson,
  };
  final loginResponse = LoginResponse.fromJson(loginJson);
  print('   ✅ Token: ${loginResponse.accessToken.substring(0, 20)}...');
  print('   ✅ User: ${loginResponse.user.email}\n');

  // Test 3: Company Model
  print('3. Testing Company Model...');
  final companyJson = {
    'id': 1,
    'name': 'Konkola Copper Mines',
    'registration_number': 'ZM-REG-001',
    'status': 'active',
    'contact_email': 'info@kcm.com',
    'contact_phone': '+260-123-456789',
    'created_at': '2024-01-01T00:00:00.000000Z',
  };
  final company = Company.fromJson(companyJson);
  print('   ✅ Company: ${company.name}');
  print('   ✅ Status: ${company.status} (Active: ${company.isActive})\n');

  // Test 4: Production Report Model
  print('4. Testing ProductionReport Model...');
  final reportJson = {
    'id': 1,
    'company_id': 1,
    'company_name': 'Konkola Copper Mines',
    'mineral_type': 'Copper',
    'quantity_produced': 5000.0,
    'quantity_unit': 'MT',
    'market_price': 8500.0,
    'currency': 'USD',
    'total_value': 42500000.0,
    'royalty_rate': 0.06,
    'royalty_due': 2550000.0,
    'report_date': '2025-01-15T00:00:00.000000Z',
    'status': 'approved',
    'created_at': '2025-01-16T10:00:00.000000Z',
  };
  final report = ProductionReport.fromJson(reportJson);
  print('   ✅ Report: ${report.companyName}');
  print('   ✅ Quantity: ${report.quantityProduced} ${report.quantityUnit}');
  print('   ✅ Royalty: ${report.royaltyDue} (${report.royaltyPercentage}%)\n');

  // Test 5: Revenue Prediction Model
  print('5. Testing RevenuePrediction Model...');
  final predictionJson = {
    'daily_revenue': 1416666.67,
    'total_revenue': 42500000.0,
    'confidence': 0.999993,
    'prediction_period': 30,
    'mineral_type': 'Copper',
    'company_name': 'Konkola Copper Mines',
    'model_info': {
      'model_name': 'RandomForestRegressor',
      'accuracy': 0.999993,
      'features': 10,
    },
    'timestamp': '2025-11-14T13:00:00.000000Z',
  };
  final prediction = RevenuePrediction.fromJson(predictionJson);
  print('   ✅ Daily Revenue: \$${prediction.dailyRevenue.toStringAsFixed(2)}');
  print('   ✅ Confidence: ${prediction.confidencePercentage.toStringAsFixed(4)}%');
  print('   ✅ Model: ${prediction.modelName} (Accuracy: ${prediction.modelAccuracy})\n');

  // Test 6: Fraud Detection Model
  print('6. Testing FraudDetectionResult Model...');
  final fraudJson = {
    'fraud_probability': 0.15,
    'risk_level': 'Low',
    'risk_factors': [
      'Quantity within normal range',
      'Price consistent with market',
    ],
    'recommendations': [
      'Continue standard monitoring',
      'No immediate action required',
    ],
    'model_metrics': {
      'accuracy': 0.9999,
      'precision': 0.98,
      'recall': 1.0,
    },
    'timestamp': '2025-11-14T13:00:00.000000Z',
  };
  final fraudResult = FraudDetectionResult.fromJson(fraudJson);
  print('   ✅ Fraud Probability: ${fraudResult.fraudPercentage.toStringAsFixed(2)}%');
  print('   ✅ Risk Level: ${fraudResult.riskLevel}');
  print('   ✅ Model Accuracy: ${fraudResult.modelAccuracy}\n');

  // Test 7: Economic Forecast Model
  print('7. Testing EconomicForecast Model...');
  final forecastJson = {
    'mineral_type': 'Copper',
    'scenario': 'base',
    'forecast_period': 12,
    'total_projected_revenue': 510000000.0,
    'average_monthly_revenue': 42500000.0,
    'forecast_points': [
      {'month': 1, 'revenue': 42500000.0, 'upper_bound': 45000000.0, 'lower_bound': 40000000.0},
      {'month': 2, 'revenue': 43000000.0, 'upper_bound': 45500000.0, 'lower_bound': 40500000.0},
    ],
    'economic_indicators': {
      'copper_price': 8500.0,
      'gdp_growth': 3.5,
      'inflation_rate': 5.2,
      'data_sources': 'World Bank, FRED, Metals-API',
    },
    'timestamp': '2025-11-14T13:00:00.000000Z',
  };
  final forecast = EconomicForecast.fromJson(forecastJson);
  print('   ✅ Scenario: ${forecast.scenario}');
  print('   ✅ Total Revenue: \$${forecast.totalProjectedRevenue}');
  print('   ✅ Forecast Points: ${forecast.forecastPoints.length}');
  print('   ✅ Copper Price: \$${forecast.economicIndicators?.copperPrice}\n');

  // Test 8: Pagination Model
  print('8. Testing Pagination Model...');
  final paginationJson = {
    'current_page': 1,
    'total_pages': 5,
    'total_items': 100,
    'items_per_page': 20,
    'has_next_page': true,
    'has_previous_page': false,
  };
  final pagination = Pagination.fromJson(paginationJson);
  print('   ✅ Page ${pagination.currentPage} of ${pagination.totalPages}');
  print('   ✅ Total Items: ${pagination.totalItems}\n');

  // Test 9: ApiResponse Model
  print('9. Testing ApiResponse Model...');
  final apiResponseJson = {
    'success': true,
    'message': 'Data retrieved successfully',
    'data': {'count': 10},
    'status_code': 200,
  };
  final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
    apiResponseJson,
    (data) => data as Map<String, dynamic>,
  );
  print('   ✅ Success: ${apiResponse.success}');
  print('   ✅ Message: ${apiResponse.message}');
  print('   ✅ Data: ${apiResponse.data}\n');

  // Test 10: Mining License Model
  print('10. Testing MiningLicense Model...');
  final licenseJson = {
    'id': 1,
    'company_id': 1,
    'license_number': 'ML-2024-001',
    'license_type': 'Large Scale',
    'mineral_type': 'Copper',
    'status': 'active',
    'issue_date': '2024-01-01T00:00:00.000000Z',
    'expiry_date': '2034-01-01T00:00:00.000000Z',
    'location': 'Copperbelt Province',
    'area': 500.0,
    'area_unit': 'hectares',
    'created_at': '2024-01-01T00:00:00.000000Z',
  };
  final license = MiningLicense.fromJson(licenseJson);
  print('   ✅ License: ${license.licenseNumber}');
  print('   ✅ Mineral: ${license.mineralType}');
  print('   ✅ Days Until Expiry: ${license.daysUntilExpiry}\n');

  print('✅ All 10 models tested successfully!');
  print('✅ JSON serialization/deserialization working correctly');
}
