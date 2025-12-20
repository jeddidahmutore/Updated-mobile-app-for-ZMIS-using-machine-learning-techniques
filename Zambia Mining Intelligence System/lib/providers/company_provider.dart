import 'package:flutter/material.dart';
import '../models/company.dart';
import '../models/pagination.dart';
import '../services/api/company_service.dart';
import '../utils/logger.dart';

/// Company Provider
/// Manages state for companies module
class CompanyProvider with ChangeNotifier {
  final CompanyService _companyService = CompanyService();

  // State
  List<Company> _companies = [];
  Company? _selectedCompany;
  PaginatedData<Company>? _paginationData;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  // Search and filter
  String _searchQuery = '';
  String? _statusFilter;

  // Getters
  List<Company> get companies => _companies;
  Company? get selectedCompany => _selectedCompany;
  PaginatedData<Company>? get paginationData => _paginationData;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String? get statusFilter => _statusFilter;

  bool get hasMore =>
      _paginationData != null &&
      _paginationData!.page < _paginationData!.totalPages;

  /// Fetch companies with pagination
  Future<void> fetchCompanies({
    int page = 1,
    int perPage = 20,
    bool loadMore = false,
  }) async {
    try {
      if (loadMore) {
        _isLoadingMore = true;
      } else {
        _isLoading = true;
        _companies = [];
      }
      _errorMessage = null;
      notifyListeners();

      final response = await _companyService.getCompanies(
        page: page,
        perPage: perPage,
        search: _searchQuery.isEmpty ? null : _searchQuery,
        status: _statusFilter,
      );

      if (response.success && response.data != null) {
        _paginationData = response.data!;

        if (loadMore) {
          _companies.addAll(response.data!.items);
        } else {
          _companies = response.data!.items;
        }

        AppLogger.info(
            'Loaded ${response.data!.items.length} companies (page $page)');
      } else {
        _errorMessage = response.message ?? 'Failed to load companies';
        AppLogger.error('Failed to load companies', _errorMessage);
      }
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      AppLogger.error('Error in fetchCompanies', e);
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Load more companies (pagination)
  Future<void> loadMore() async {
    if (_isLoadingMore || !hasMore) return;

    final nextPage = (_paginationData?.page ?? 0) + 1;
    await fetchCompanies(
      page: nextPage,
      perPage: _paginationData?.perPage ?? 20,
      loadMore: true,
    );
  }

  /// Refresh companies (pull to refresh)
  Future<void> refreshCompanies() async {
    await fetchCompanies(page: 1);
  }

  /// Search companies
  void searchCompanies(String query) {
    _searchQuery = query;
    fetchCompanies(page: 1);
  }

  /// Filter by status
  void filterByStatus(String? status) {
    _statusFilter = status;
    fetchCompanies(page: 1);
  }

  /// Clear filters
  void clearFilters() {
    _searchQuery = '';
    _statusFilter = null;
    fetchCompanies(page: 1);
  }

  /// Fetch company by ID
  Future<bool> fetchCompanyById(int id) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      _selectedCompany = null;
      notifyListeners();

      final response = await _companyService.getCompanyById(id);

      if (response.success && response.data != null) {
        _selectedCompany = response.data!;
        AppLogger.info('Loaded company: ${_selectedCompany!.name}');
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.message ?? 'Failed to load company';
        AppLogger.error('Failed to load company', _errorMessage);
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      AppLogger.error('Error in fetchCompanyById', e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create new company
  Future<bool> createCompany({
    required String name,
    required String registrationNumber,
    required String status,
    String? contactEmail,
    String? contactPhone,
    String? address,
    String? website,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await _companyService.createCompany(
        name: name,
        registrationNumber: registrationNumber,
        status: status,
        contactEmail: contactEmail,
        contactPhone: contactPhone,
        address: address,
        website: website,
      );

      if (response.success && response.data != null) {
        // Add new company to the beginning of the list
        _companies.insert(0, response.data!);
        AppLogger.info('Company created: ${response.data!.name}');
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.message ?? 'Failed to create company';
        AppLogger.error('Failed to create company', _errorMessage);
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      AppLogger.error('Error in createCompany', e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update company
  Future<bool> updateCompany({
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
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await _companyService.updateCompany(
        id: id,
        name: name,
        registrationNumber: registrationNumber,
        status: status,
        contactEmail: contactEmail,
        contactPhone: contactPhone,
        address: address,
        website: website,
      );

      if (response.success && response.data != null) {
        // Update company in the list
        final index = _companies.indexWhere((c) => c.id == id);
        if (index != -1) {
          _companies[index] = response.data!;
        }

        // Update selected company if it's the same
        if (_selectedCompany?.id == id) {
          _selectedCompany = response.data!;
        }

        AppLogger.info('Company updated: ${response.data!.name}');
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.message ?? 'Failed to update company';
        AppLogger.error('Failed to update company', _errorMessage);
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      AppLogger.error('Error in updateCompany', e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Delete company
  Future<bool> deleteCompany(int id) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final response = await _companyService.deleteCompany(id);

      if (response.success) {
        // Remove company from the list
        _companies.removeWhere((c) => c.id == id);

        // Clear selected company if it's the same
        if (_selectedCompany?.id == id) {
          _selectedCompany = null;
        }

        AppLogger.info('Company deleted');
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.message ?? 'Failed to delete company';
        AppLogger.error('Failed to delete company', _errorMessage);
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'An unexpected error occurred';
      AppLogger.error('Error in deleteCompany', e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear selected company
  void clearSelectedCompany() {
    _selectedCompany = null;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
