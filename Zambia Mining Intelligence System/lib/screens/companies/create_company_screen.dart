import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/company_provider.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_button.dart';
import '../../constants/app_colors.dart';
import '../../utils/validators.dart';

/// Create Company Screen
/// Form to create a new mining company (admin/regulator only)
class CreateCompanyScreen extends StatefulWidget {
  const CreateCompanyScreen({super.key});

  @override
  State<CreateCompanyScreen> createState() => _CreateCompanyScreenState();
}

class _CreateCompanyScreenState extends State<CreateCompanyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _registrationNumberController = TextEditingController();
  final _contactEmailController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _websiteController = TextEditingController();

  String _selectedStatus = 'active';

  @override
  void dispose() {
    _nameController.dispose();
    _registrationNumberController.dispose();
    _contactEmailController.dispose();
    _contactPhoneController.dispose();
    _addressController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<CompanyProvider>();

    final success = await provider.createCompany(
      name: _nameController.text.trim(),
      registrationNumber: _registrationNumberController.text.trim(),
      status: _selectedStatus,
      contactEmail: _contactEmailController.text.trim().isEmpty
          ? null
          : _contactEmailController.text.trim(),
      contactPhone: _contactPhoneController.text.trim().isEmpty
          ? null
          : _contactPhoneController.text.trim(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      website: _websiteController.text.trim().isEmpty
          ? null
          : _websiteController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Company created successfully'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Failed to create company'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Company'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<CompanyProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),

                    // Company Name (Required)
                    CustomTextField(
                      controller: _nameController,
                      label: 'Company Name',
                      hint: 'Enter company name',
                      prefixIcon: Icons.business,
                      validator: Validators.required,
                      enabled: !provider.isLoading,
                    ),
                    const SizedBox(height: 16),

                    // Registration Number (Required)
                    CustomTextField(
                      controller: _registrationNumberController,
                      label: 'Registration Number',
                      hint: 'Enter registration number',
                      prefixIcon: Icons.badge,
                      validator: Validators.required,
                      enabled: !provider.isLoading,
                    ),
                    const SizedBox(height: 16),

                    // Status Dropdown (Required)
                    _buildStatusDropdown(provider.isLoading),
                    const SizedBox(height: 16),

                    // Contact Email (Optional)
                    CustomTextField(
                      controller: _contactEmailController,
                      label: 'Contact Email (Optional)',
                      hint: 'Enter email address',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return null; // Optional field
                        }
                        return Validators.email(value);
                      },
                      enabled: !provider.isLoading,
                    ),
                    const SizedBox(height: 16),

                    // Contact Phone (Optional)
                    CustomTextField(
                      controller: _contactPhoneController,
                      label: 'Contact Phone (Optional)',
                      hint: 'Enter phone number',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      enabled: !provider.isLoading,
                    ),
                    const SizedBox(height: 16),

                    // Website (Optional)
                    CustomTextField(
                      controller: _websiteController,
                      label: 'Website (Optional)',
                      hint: 'Enter website URL',
                      prefixIcon: Icons.language,
                      keyboardType: TextInputType.url,
                      enabled: !provider.isLoading,
                    ),
                    const SizedBox(height: 16),

                    // Address (Optional)
                    CustomTextField(
                      controller: _addressController,
                      label: 'Address (Optional)',
                      hint: 'Enter physical address',
                      prefixIcon: Icons.location_on_outlined,
                      maxLines: 3,
                      enabled: !provider.isLoading,
                    ),
                    const SizedBox(height: 32),

                    // Submit Button
                    CustomButton(
                      onPressed: provider.isLoading ? null : _handleSubmit,
                      text: 'Create Company',
                      isLoading: provider.isLoading,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 16),

                    // Cancel Button
                    OutlinedButton(
                      onPressed: provider.isLoading
                          ? null
                          : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusDropdown(bool isLoading) {
    return DropdownButtonFormField<String>(
      initialValue: _selectedStatus,
      decoration: InputDecoration(
        labelText: 'Status',
        prefixIcon: const Icon(Icons.toggle_on),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
      items: const [
        DropdownMenuItem(
          value: 'active',
          child: Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.success, size: 20),
              SizedBox(width: 8),
              Text('Active'),
            ],
          ),
        ),
        DropdownMenuItem(
          value: 'inactive',
          child: Row(
            children: [
              Icon(Icons.cancel, color: AppColors.error, size: 20),
              SizedBox(width: 8),
              Text('Inactive'),
            ],
          ),
        ),
        DropdownMenuItem(
          value: 'suspended',
          child: Row(
            children: [
              Icon(Icons.pause_circle, color: AppColors.warning, size: 20),
              SizedBox(width: 8),
              Text('Suspended'),
            ],
          ),
        ),
      ],
      onChanged: isLoading
          ? null
          : (value) {
              if (value != null) {
                setState(() {
                  _selectedStatus = value;
                });
              }
            },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select a status';
        }
        return null;
      },
    );
  }
}
