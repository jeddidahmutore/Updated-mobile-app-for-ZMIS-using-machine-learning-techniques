import 'package:dio/dio.dart';
import '../../models/company.dart';
import '../../models/api_response.dart';
import '../../models/pagination.dart';
import '../../constants/api_endpoints.dart';
import '../../utils/api_client.dart';
import '../../utils/logger.dart';

/// Company Service
/// Handles all company-related API calls
class CompanyService {
  final ApiClient _apiClient = ApiClient();

  /// Get paginated list of companies
  Future<ApiResponse<PaginatedData<Company>>> getCompanies({
    int page = 1,
    int perPage = 20,
    String? search,
    String? status,
  }) async {
    try {
      AppLogger.info('Fetching companies: page=$page, perPage=$perPage');

      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }

      final response = await _apiClient.get(
        ApiEndpoints.companies,
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        AppLogger.debug('Companies response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        // Handle different response formats
        final data = responseData['data'] ?? responseData;

        // Extract items - check multiple possible keys
        final List<dynamic> itemsList;
        if (data is List) {
          itemsList = data;
        } else if (data is Map) {
          // Try different possible keys
          if (data.containsKey('companies')) {
            itemsList = data['companies'] as List;
          } else if (data.containsKey('items')) {
            itemsList = data['items'] as List;
          } else if (data.containsKey('data') && data['data'] is List) {
            itemsList = data['data'] as List;
          } else {
            // Return empty list if no items found
            itemsList = [];
          }
        } else {
          // Return empty list if data format is unexpected
          itemsList = [];
        }

        final companies = itemsList
            .map((json) => Company.fromJson(json as Map<String, dynamic>))
            .toList();

        // Extract pagination metadata
        final total = (data is Map ? data['total'] : itemsList.length) as int? ?? itemsList.length;
        final currentPage = (data is Map ? (data['page'] ?? data['current_page']) : page) as int? ?? page;
        final itemsPerPage = (data is Map ? (data['per_page'] ?? data['items_per_page']) : perPage) as int? ?? perPage;
        final pages = (data is Map ? (data['total_pages'] ?? data['pages']) : 1) as int? ?? ((total / itemsPerPage).ceil());

        final paginatedData = PaginatedData<Company>(
          items: companies,
          total: total,
          page: currentPage,
          perPage: itemsPerPage,
          totalPages: pages,
        );

        AppLogger.info('Fetched ${companies.length} companies');

        return ApiResponse.success(
          data: paginatedData,
          message: responseData['message'] ?? 'Companies fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch companies');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching companies', e);
      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to fetch companies',
        errors: e.response?.data['errors'],
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching companies', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Get company by ID
  Future<ApiResponse<Company>> getCompanyById(int id) async {
    try {
      AppLogger.info('Fetching company with ID: $id');

      final response = await _apiClient.get(ApiEndpoints.companyById(id));

      if (response.statusCode == 200) {
        AppLogger.debug('Get company response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        // Extract company data - handle different response formats
        final companyData = responseData['data'] ?? responseData['company'] ?? responseData;

        if (companyData == null) {
          throw Exception('Company data not found in response');
        }

        final company = Company.fromJson(companyData as Map<String, dynamic>);

        AppLogger.info('Fetched company: ${company.name}');

        return ApiResponse.success(
          data: company,
          message: responseData['message'] ?? 'Company fetched successfully',
        );
      } else {
        throw Exception('Failed to fetch company');
      }
    } on DioException catch (e) {
      AppLogger.error('Error fetching company', e);
      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to fetch company',
        errors: e.response?.data['errors'],
      );
    } catch (e) {
      AppLogger.error('Unexpected error fetching company', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Create new company
  Future<ApiResponse<Company>> createCompany({
    required String name,
    required String registrationNumber,
    required String status,
    String? contactEmail,
    String? contactPhone,
    String? address,
    String? website,
  }) async {
    try {
      AppLogger.info('Creating company: $name');

      final data = {
        'name': name,
        'registration_number': registrationNumber,
        'status': status,
        if (contactEmail != null) 'contact_email': contactEmail,
        if (contactPhone != null) 'contact_phone': contactPhone,
        if (address != null) 'address': address,
        if (website != null) 'website': website,
      };

      final response = await _apiClient.post(
        ApiEndpoints.companies,
        data: data,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        AppLogger.debug('Create company response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        // Extract company data - handle different response formats
        final companyData = responseData['data'] ?? responseData['company'] ?? responseData;

        if (companyData == null) {
          throw Exception('Company data not found in response');
        }

        final company = Company.fromJson(companyData as Map<String, dynamic>);

        AppLogger.info('Company created: ${company.name}');

        return ApiResponse.success(
          data: company,
          message: responseData['message'] ?? 'Company created successfully',
        );
      } else {
        throw Exception('Failed to create company');
      }
    } on DioException catch (e) {
      AppLogger.error('Error creating company', e);
      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to create company',
        errors: e.response?.data['errors'],
      );
    } catch (e) {
      AppLogger.error('Unexpected error creating company', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Update company
  Future<ApiResponse<Company>> updateCompany({
    required int id,
    String? name,
    String? registrationNumber,
    String? status,
    String? contactEmail,
    String? contactPhone,
    String? address,
    String? website,
  }) async {
    try {
      AppLogger.info('Updating company with ID: $id');

      final data = <String, dynamic>{};

      if (name != null) data['name'] = name;
      if (registrationNumber != null) {
        data['registration_number'] = registrationNumber;
      }
      if (status != null) data['status'] = status;
      if (contactEmail != null) data['contact_email'] = contactEmail;
      if (contactPhone != null) data['contact_phone'] = contactPhone;
      if (address != null) data['address'] = address;
      if (website != null) data['website'] = website;

      final response = await _apiClient.put(
        ApiEndpoints.companyById(id),
        data: data,
      );

      if (response.statusCode == 200) {
        AppLogger.debug('Update company response: ${response.data}');

        final responseData = response.data;
        if (responseData == null) {
          throw Exception('Response data is null');
        }

        // Extract company data - handle different response formats
        final companyData = responseData['data'] ?? responseData['company'] ?? responseData;

        if (companyData == null) {
          throw Exception('Company data not found in response');
        }

        final company = Company.fromJson(companyData as Map<String, dynamic>);

        AppLogger.info('Company updated: ${company.name}');

        return ApiResponse.success(
          data: company,
          message: responseData['message'] ?? 'Company updated successfully',
        );
      } else {
        throw Exception('Failed to update company');
      }
    } on DioException catch (e) {
      AppLogger.error('Error updating company', e);
      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to update company',
        errors: e.response?.data['errors'],
      );
    } catch (e) {
      AppLogger.error('Unexpected error updating company', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }

  /// Delete company
  Future<ApiResponse<void>> deleteCompany(int id) async {
    try {
      AppLogger.info('Deleting company with ID: $id');

      final response = await _apiClient.delete(ApiEndpoints.companyById(id));

      if (response.statusCode == 200 || response.statusCode == 204) {
        AppLogger.info('Company deleted');

        return ApiResponse.success(
          message: response.data?['message'] ?? 'Company deleted successfully',
        );
      } else {
        throw Exception('Failed to delete company');
      }
    } on DioException catch (e) {
      AppLogger.error('Error deleting company', e);
      return ApiResponse.error(
        message: e.response?.data['message'] ?? 'Failed to delete company',
        errors: e.response?.data['errors'],
      );
    } catch (e) {
      AppLogger.error('Unexpected error deleting company', e);
      return ApiResponse.error(
        message: 'An unexpected error occurred',
      );
    }
  }
}
