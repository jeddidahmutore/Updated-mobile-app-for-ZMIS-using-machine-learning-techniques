import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import '../../providers/report_provider.dart';
import '../../providers/company_provider.dart';
import '../../models/company.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_button.dart';
import '../../constants/app_colors.dart';
import '../../services/api/report_service.dart';

/// Create Report Screen
/// Form to create a new production report with auto-royalty calculation
class CreateReportScreen extends StatefulWidget {
  const CreateReportScreen({super.key});

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _notesController = TextEditingController();

  Company? _selectedCompany;
  String _selectedMineralType = 'Copper';
  String _selectedQuantityUnit = 'MT';
  String _selectedCurrency = 'USD';
  DateTime _selectedDate = DateTime.now();
  bool _isSubmitting = false;

  // Auto-calculated values
  double _totalValue = 0.0;
  double _royaltyDue = 0.0;
  final double _royaltyRate = 0.06; // 6% fixed rate

  final List<String> _mineralTypes = ['Copper', 'Cobalt', 'Gold', 'Emerald', 'Other'];
  final List<String> _quantityUnits = ['MT', 'kg', 'g', 'oz'];
  final List<String> _currencies = ['USD', 'ZMW', 'EUR', 'GBP'];

  @override
  void initState() {
    super.initState();
    _loadCompanies();
    _quantityController.addListener(_calculateValues);
    _priceController.addListener(_calculateValues);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _loadCompanies() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CompanyProvider>().fetchCompanies();
    });
  }

  void _calculateValues() {
    final quantity = double.tryParse(_quantityController.text) ?? 0.0;
    final price = double.tryParse(_priceController.text) ?? 0.0;

    setState(() {
      _totalValue = quantity * price;
      _royaltyDue = _totalValue * _royaltyRate;
    });
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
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

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submitReport() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedCompany == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a company'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final reportProvider = context.read<ReportProvider>();

    final response = await reportProvider.createReport(
      companyId: _selectedCompany!.id,
      mineralType: _selectedMineralType,
      quantityProduced: double.parse(_quantityController.text),
      quantityUnit: _selectedQuantityUnit,
      marketPrice: double.parse(_priceController.text),
      currency: _selectedCurrency,
      reportDate: _selectedDate,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    setState(() {
      _isSubmitting = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response.message ?? 'Operation completed'),
          backgroundColor: response.success ? AppColors.success : AppColors.error,
        ),
      );

      if (response.success) {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _uploadCSV() async {
    try {
      // Pick CSV file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true,
      );

      if (result != null && result.files.single.bytes != null) {
        setState(() {
          _isSubmitting = true;
        });

        // Convert bytes to string
        final csvString = utf8.decode(result.files.single.bytes!);

        // Upload to backend
        final reportService = ReportService();
        final response = await reportService.bulkUploadReports(csvData: csvString);

        setState(() {
          _isSubmitting = false;
        });

        if (mounted) {
          if (response.success) {
            final data = response.data!;
            final successCount = data['success_count'] ?? 0;
            final errorCount = data['error_count'] ?? 0;
            final errors = data['errors'] as List<dynamic>?;

            // Show success dialog with details
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Bulk Upload Results'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('✓ Successfully uploaded: $successCount reports',
                          style: const TextStyle(color: AppColors.success)),
                      if (errorCount > 0) ...[
                        const SizedBox(height: 8),
                        Text('✗ Failed: $errorCount reports',
                            style: const TextStyle(color: AppColors.error)),
                        if (errors != null && errors.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const Text('Errors:',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          ...errors.take(5).map((error) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  'Row ${error['row']}: ${error['error']}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              )),
                          if (errors.length > 5)
                            Text('... and ${errors.length - 5} more errors'),
                        ],
                      ],
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context); // Close dialog
                      if (successCount > 0) {
                        Navigator.pop(context); // Return to previous screen
                      }
                    },
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(response.message ?? 'Upload failed'),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
      }
    } catch (e) {
      setState(() {
        _isSubmitting = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error uploading CSV: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Production Report'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // CSV Upload Section
              Card(
                elevation: 2,
                color: AppColors.info.withAlpha(26),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.upload_file, color: AppColors.info, size: 24),
                          const SizedBox(width: 8),
                          const Text(
                            'Bulk Upload from CSV',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Upload multiple production reports at once using a CSV file with the following columns:',
                        style: TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'company_id, report_date, mineral_type, quantity_produced, unit, market_price',
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: 'monospace',
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      CustomButton(
                        text: 'Upload CSV File',
                        onPressed: _uploadCSV,
                        isLoading: _isSubmitting,
                        icon: Icons.file_upload,
                        width: double.infinity,
                        color: AppColors.info,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'OR Create Single Report',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Expanded(child: Divider()),
                ],
              ),

              const SizedBox(height: 24),

              // Company Selection
              _buildCompanyDropdown(),

              const SizedBox(height: 20),

              // Mineral Type
              _buildDropdown(
                label: 'Mineral Type',
                value: _selectedMineralType,
                items: _mineralTypes,
                icon: Icons.diamond,
                onChanged: (value) {
                  setState(() {
                    _selectedMineralType = value!;
                  });
                },
              ),

              const SizedBox(height: 20),

              // Production Quantity
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: CustomTextField(
                      controller: _quantityController,
                      label: 'Quantity Produced',
                      hint: 'Enter quantity',
                      prefixIcon: Icons.inventory_2,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Invalid number';
                        }
                        if (double.parse(value) <= 0) {
                          return 'Must be > 0';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDropdown(
                      label: 'Unit',
                      value: _selectedQuantityUnit,
                      items: _quantityUnits,
                      onChanged: (value) {
                        setState(() {
                          _selectedQuantityUnit = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Market Price
              Row(
                children: [
                  Expanded(
                    child: _buildDropdown(
                      label: 'Currency',
                      value: _selectedCurrency,
                      items: _currencies,
                      onChanged: (value) {
                        setState(() {
                          _selectedCurrency = value!;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: CustomTextField(
                      controller: _priceController,
                      label: 'Market Price per Unit',
                      hint: 'Enter price',
                      prefixIcon: Icons.attach_money,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Required';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Invalid number';
                        }
                        if (double.parse(value) <= 0) {
                          return 'Must be > 0';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Report Date
              _buildDateSelector(),

              const SizedBox(height: 20),

              // Royalty Calculation Card
              _buildRoyaltyCard(),

              const SizedBox(height: 20),

              // Notes
              CustomTextField(
                controller: _notesController,
                label: 'Notes (Optional)',
                hint: 'Add any additional notes...',
                prefixIcon: Icons.note,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
              ),

              const SizedBox(height: 32),

              // Submit Button
              CustomButton(
                text: 'Submit Report',
                onPressed: _submitReport,
                isLoading: _isSubmitting,
                icon: Icons.send,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyDropdown() {
    return Consumer<CompanyProvider>(
      builder: (context, provider, child) {
        // Filter only active companies
        final activeCompanies = provider.companies.where((c) => c.isActive).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Company',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<Company>(
              value: _selectedCompany,
              decoration: InputDecoration(
                hintText: 'Select company',
                prefixIcon: const Icon(Icons.business, color: AppColors.primary),
                filled: true,
                fillColor: AppColors.surfaceAlt,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
              items: activeCompanies.map((company) {
                return DropdownMenuItem<Company>(
                  value: company,
                  child: Text(company.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCompany = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select a company';
                }
                return null;
              },
            ),
            if (provider.isLoading && activeCompanies.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Loading companies...',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    IconData? icon,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            prefixIcon: icon != null ? Icon(icon, color: AppColors.primary) : null,
            filled: true,
            fillColor: AppColors.surfaceAlt,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Report Date',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _selectDate,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: AppColors.primary),
                const SizedBox(width: 12),
                Text(
                  DateFormat('MMMM dd, yyyy').format(_selectedDate),
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoyaltyCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.success.withAlpha(77), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calculate, color: AppColors.success, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Royalty Calculation',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildCalculationRow(
              'Total Production Value',
              '$_selectedCurrency ${_formatCurrency(_totalValue)}',
            ),
            const SizedBox(height: 8),
            _buildCalculationRow(
              'Royalty Rate',
              '${(_royaltyRate * 100).toStringAsFixed(0)}%',
            ),
            const Divider(height: 24, thickness: 2),
            _buildCalculationRow(
              'Royalty Due',
              '$_selectedCurrency ${_formatCurrency(_royaltyDue)}',
              isTotal: true,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.info.withAlpha(26),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline,
                      size: 16, color: AppColors.info.withAlpha(204)),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Royalty is automatically calculated at 6% of total production value',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.info,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalculationRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: FontWeight.bold,
            color: isTotal ? AppColors.success : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat('#,##0.00');
    return formatter.format(amount);
  }
}
