import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/company.dart';
import '../../constants/app_colors.dart';

/// Company Detail Screen
/// Shows detailed information about a specific company
class CompanyDetailScreen extends StatelessWidget {
  const CompanyDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get company from route arguments
    final company = ModalRoute.of(context)?.settings.arguments as Company?;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Company Details'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: company == null
          ? _buildNotFoundState(context)
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Card
                  _buildHeaderCard(company),

                  const SizedBox(height: 16),

                  // Information Section
                  _buildInfoSection(company),

                  const SizedBox(height: 16),

                  // Contact Section
                  _buildContactSection(company),

                  const SizedBox(height: 16),

                  // Dates Section
                  _buildDatesSection(company),

                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderCard(company) {
    Color statusColor;
    IconData statusIcon;

    if (company.isActive) {
      statusColor = AppColors.success;
      statusIcon = Icons.check_circle;
    } else if (company.isSuspended) {
      statusColor = AppColors.warning;
      statusIcon = Icons.pause_circle;
    } else {
      statusColor = AppColors.error;
      statusIcon = Icons.cancel;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            AppColors.primary.withAlpha(204),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.business,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  company.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  statusIcon,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Text(
                  company.status.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(company) {
    return _buildSection(
      title: 'Company Information',
      icon: Icons.info_outline,
      children: [
        _buildDetailRow(
          icon: Icons.badge,
          label: 'Registration Number',
          value: company.registrationNumber,
        ),
        if (company.website != null) ...[
          const Divider(),
          _buildDetailRow(
            icon: Icons.language,
            label: 'Website',
            value: company.website!,
          ),
        ],
      ],
    );
  }

  Widget _buildContactSection(company) {
    if (company.contactEmail == null &&
        company.contactPhone == null &&
        company.address == null) {
      return const SizedBox.shrink();
    }

    return _buildSection(
      title: 'Contact Information',
      icon: Icons.contact_phone_outlined,
      children: [
        if (company.contactEmail != null) ...[
          _buildDetailRow(
            icon: Icons.email_outlined,
            label: 'Email',
            value: company.contactEmail!,
          ),
        ],
        if (company.contactPhone != null) ...[
          if (company.contactEmail != null) const Divider(),
          _buildDetailRow(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: company.contactPhone!,
          ),
        ],
        if (company.address != null) ...[
          if (company.contactEmail != null || company.contactPhone != null)
            const Divider(),
          _buildDetailRow(
            icon: Icons.location_on_outlined,
            label: 'Address',
            value: company.address!,
            maxLines: 3,
          ),
        ],
      ],
    );
  }

  Widget _buildDatesSection(company) {
    return _buildSection(
      title: 'Registration Details',
      icon: Icons.calendar_today_outlined,
      children: [
        _buildDetailRow(
          icon: Icons.event_available,
          label: 'Created On',
          value: DateFormat('MMMM dd, yyyy - hh:mm a').format(company.createdAt),
        ),
        if (company.updatedAt != null) ...[
          const Divider(),
          _buildDetailRow(
            icon: Icons.update,
            label: 'Last Updated',
            value: DateFormat('MMMM dd, yyyy - hh:mm a')
                .format(company.updatedAt!),
          ),
        ],
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      elevation: 2,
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
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: AppColors.primary.withAlpha(179),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                  maxLines: maxLines,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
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
              'Error Loading Company',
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
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Go Back'),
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

  Widget _buildNotFoundState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.business_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Company Not Found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Go Back'),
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
}
