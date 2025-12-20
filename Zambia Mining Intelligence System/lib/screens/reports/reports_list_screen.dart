import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/production_report.dart';
import '../../providers/report_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/cards/report_card.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../constants/app_colors.dart';

/// Reports List Screen
/// Display paginated list of production reports with search and filters
class ReportsListScreen extends StatefulWidget {
  const ReportsListScreen({super.key});

  @override
  State<ReportsListScreen> createState() => _ReportsListScreenState();
}

class _ReportsListScreenState extends State<ReportsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _selectedStatus;
  String? _selectedMineralType;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadReports();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadReports() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportProvider>().fetchReports();
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      context.read<ReportProvider>().loadMore();
    }
  }

  void _onSearch(String query) {
    context.read<ReportProvider>().searchReports(query);
  }

  void _onStatusFilter(String? status) {
    setState(() {
      _selectedStatus = status;
    });
    context.read<ReportProvider>().filterByStatus(status);
  }

  void _onMineralTypeFilter(String? mineralType) {
    setState(() {
      _selectedMineralType = mineralType;
    });
    context.read<ReportProvider>().filterByMineralType(mineralType);
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      context
          .read<ReportProvider>()
          .filterByDateRange(picked.start, picked.end);
    }
  }

  void _clearDateRange() {
    setState(() {
      _startDate = null;
      _endDate = null;
    });
    context.read<ReportProvider>().filterByDateRange(null, null);
  }

  void _onClearFilters() {
    setState(() {
      _searchController.clear();
      _selectedStatus = null;
      _selectedMineralType = null;
      _startDate = null;
      _endDate = null;
    });
    context.read<ReportProvider>().clearFilters();
  }

  Future<void> _onRefresh() async {
    await context.read<ReportProvider>().refreshReports();
  }

  void _navigateToDetail(ProductionReport report) {
    Navigator.pushNamed(
      context,
      '/reports/detail',
      arguments: report,
    );
  }

  void _navigateToCreate() {
    Navigator.pushNamed(context, '/reports/create');
  }

  bool _canCreateReport() {
    final authProvider = context.read<AuthProvider>();
    final role = authProvider.user?.role.toLowerCase();
    return role == 'admin' || role == 'company_user';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Production Reports'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_off),
            tooltip: 'Clear Filters',
            onPressed: _onClearFilters,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          _buildSearchBar(),

          // Filter Chips Row
          _buildFiltersRow(),

          // Reports List
          Expanded(
            child: Consumer<ReportProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.reports.isEmpty) {
                  return const Center(child: LoadingIndicator());
                }

                if (provider.errorMessage != null &&
                    provider.reports.isEmpty) {
                  return _buildErrorState(provider.errorMessage!);
                }

                if (provider.reports.isEmpty) {
                  return _buildEmptyState();
                }

                return RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: ListView.builder(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: provider.reports.length +
                        (provider.isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == provider.reports.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: LoadingIndicator()),
                        );
                      }

                      final report = provider.reports[index];
                      return ReportCard(
                        report: report,
                        onTap: () => _navigateToDetail(report),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _canCreateReport()
          ? FloatingActionButton.extended(
              onPressed: _navigateToCreate,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('New Report'),
            )
          : null,
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search reports...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    _onSearch('');
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onChanged: _onSearch,
      ),
    );
  }

  Widget _buildFiltersRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Status Filter
            _buildFilterChipGroup(
              label: 'Status',
              items: [
                ('All', null),
                ('Pending', 'pending'),
                ('Approved', 'approved'),
                ('Rejected', 'rejected'),
              ],
              selectedValue: _selectedStatus,
              onSelected: _onStatusFilter,
            ),

            const SizedBox(width: 16),

            // Mineral Type Filter
            _buildFilterChipGroup(
              label: 'Mineral',
              items: [
                ('All', null),
                ('Copper', 'Copper'),
                ('Cobalt', 'Cobalt'),
                ('Gold', 'Gold'),
                ('Emerald', 'Emerald'),
              ],
              selectedValue: _selectedMineralType,
              onSelected: _onMineralTypeFilter,
            ),

            const SizedBox(width: 16),

            // Date Range Filter
            _buildDateRangeChip(),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChipGroup({
    required String label,
    required List<(String, String?)> items,
    required String? selectedValue,
    required Function(String?) onSelected,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label:',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(width: 8),
        ...items.map((item) {
          final isSelected = selectedValue == item.$2;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              label: Text(item.$1),
              selected: isSelected,
              onSelected: (selected) {
                // Always allow selection, clicking selected chip does nothing
                if (selected) {
                  onSelected(item.$2);
                }
              },
              selectedColor: AppColors.primary.withAlpha(51),
              checkmarkColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? AppColors.primary : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 11,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDateRangeChip() {
    final hasDateRange = _startDate != null && _endDate != null;
    return Row(
      children: [
        ActionChip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.date_range, size: 14),
              const SizedBox(width: 4),
              Text(
                hasDateRange
                    ? '${DateFormat('MMM dd').format(_startDate!)} - ${DateFormat('MMM dd').format(_endDate!)}'
                    : 'Date Range',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: hasDateRange ? FontWeight.bold : FontWeight.normal,
                  color: hasDateRange ? AppColors.primary : Colors.black87,
                ),
              ),
            ],
          ),
          onPressed: _selectDateRange,
          backgroundColor: hasDateRange
              ? AppColors.primary.withAlpha(51)
              : Colors.grey.shade200,
        ),
        if (hasDateRange) ...[
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.close, size: 16),
            onPressed: _clearDateRange,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Clear Date Range',
          ),
        ],
      ],
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            const Text(
              'Error Loading Reports',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadReports,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.description_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'No Reports Found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _searchController.text.isNotEmpty ||
                      _selectedStatus != null ||
                      _selectedMineralType != null ||
                      _startDate != null
                  ? 'Try adjusting your search or filters'
                  : 'No production reports have been submitted yet',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
            if (_canCreateReport()) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _navigateToCreate,
                icon: const Icon(Icons.add),
                label: const Text('Create Report'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
