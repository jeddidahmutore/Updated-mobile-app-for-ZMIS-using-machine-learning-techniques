import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/production_report.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../../constants/app_colors.dart';

/// Report Detail Screen
/// Shows detailed information about a specific production report
class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get report from route arguments
    final report = ModalRoute.of(context)?.settings.arguments as ProductionReport?;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Details'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (report != null && _canApprove(context) && report.isPending)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) => _handleAction(context, report, value),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'approve',
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: AppColors.success),
                      SizedBox(width: 8),
                      Text('Approve Report'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'reject',
                  child: Row(
                    children: [
                      Icon(Icons.cancel, color: AppColors.error),
                      SizedBox(width: 8),
                      Text('Reject Report'),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
      body: report == null
          ? _buildNotFoundState(context)
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Card
                  _buildHeaderCard(report),

                  const SizedBox(height: 16),

                  // Company & Mineral Info
                  _buildCompanySection(report),

                  const SizedBox(height: 16),

                  // Production Details
                  _buildProductionSection(report),

                  const SizedBox(height: 16),

                  // Financial Breakdown
                  _buildFinancialSection(report),

                  const SizedBox(height: 16),

                  // Royalty Calculation
                  _buildRoyaltySection(report),

                  if (report.notes != null) ...[
                    const SizedBox(height: 16),
                    _buildNotesSection(report),
                  ],

                  const SizedBox(height: 16),

                  // Approval Details
                  if (report.approvedBy != null || report.approvedAt != null)
                    _buildApprovalSection(report),

                  const SizedBox(height: 16),

                  // Dates Section
                  _buildDatesSection(report),

                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  bool _canApprove(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final role = authProvider.user?.role.toLowerCase();
    return role == 'admin' || role == 'regulator';
  }

  Future<void> _handleAction(
      BuildContext context, ProductionReport report, String action) async {
    final provider = context.read<ReportProvider>();

    String newStatus;
    String message;

    if (action == 'approve') {
      newStatus = 'approved';
      message = 'Are you sure you want to approve this report?';
    } else {
      newStatus = 'rejected';
      message = 'Are you sure you want to reject this report?';
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${action == 'approve' ? 'Approve' : 'Reject'} Report'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  action == 'approve' ? AppColors.success : AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: Text(action == 'approve' ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final response = await provider.updateReportStatus(
        id: report.id,
        status: newStatus,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message ?? 'Operation completed'),
            backgroundColor:
                response.success ? AppColors.success : AppColors.error,
          ),
        );

        if (response.success) {
          Navigator.pop(context);
        }
      }
    }
  }

  Widget _buildHeaderCard(ProductionReport report) {
    Color statusColor;
    IconData statusIcon;

    if (report.isApproved) {
      statusColor = AppColors.success;
      statusIcon = Icons.check_circle;
    } else if (report.isRejected) {
      statusColor = AppColors.error;
      statusIcon = Icons.cancel;
    } else {
      statusColor = AppColors.warning;
      statusIcon = Icons.pending;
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
                Icons.description,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Production Report #${report.id}',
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
                  report.status.toUpperCase(),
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

  Widget _buildCompanySection(ProductionReport report) {
    return _buildSection(
      title: 'Company & Mineral Information',
      icon: Icons.business,
      children: [
        _buildDetailRow(
          icon: Icons.business,
          label: 'Company Name',
          value: report.companyName,
        ),
        const Divider(),
        _buildDetailRow(
          icon: Icons.diamond,
          label: 'Mineral Type',
          value: report.mineralType,
        ),
        const Divider(),
        _buildDetailRow(
          icon: Icons.calendar_today,
          label: 'Report Date',
          value: DateFormat('MMMM dd, yyyy').format(report.reportDate),
        ),
      ],
    );
  }

  Widget _buildProductionSection(ProductionReport report) {
    return _buildSection(
      title: 'Production Details',
      icon: Icons.inventory_2,
      children: [
        _buildDetailRow(
          icon: Icons.scale,
          label: 'Quantity Produced',
          value: '${_formatNumber(report.quantityProduced)} ${report.quantityUnit}',
        ),
        const Divider(),
        _buildDetailRow(
          icon: Icons.attach_money,
          label: 'Market Price per Unit',
          value: '${report.currency} ${_formatCurrency(report.marketPrice)}',
        ),
      ],
    );
  }

  Widget _buildFinancialSection(ProductionReport report) {
    return _buildSection(
      title: 'Financial Summary',
      icon: Icons.account_balance_wallet,
      children: [
        _buildDetailRow(
          icon: Icons.monetization_on,
          label: 'Total Production Value',
          value: '${report.currency} ${_formatCurrency(report.totalValue)}',
          valueColor: AppColors.primary,
        ),
        const Divider(),
        _buildDetailRow(
          icon: Icons.paid,
          label: 'Currency',
          value: report.currency,
        ),
      ],
    );
  }

  Widget _buildRoyaltySection(ProductionReport report) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildCalculationRow(
              'Production Value',
              '${report.currency} ${_formatCurrency(report.totalValue)}',
            ),
            const SizedBox(height: 8),
            _buildCalculationRow(
              'Royalty Rate',
              '${report.royaltyPercentage.toStringAsFixed(1)}%',
            ),
            const Divider(height: 24, thickness: 2),
            _buildCalculationRow(
              'Royalty Due',
              '${report.currency} ${_formatCurrency(report.royaltyDue)}',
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
                  Expanded(
                    child: Text(
                      'Calculation: ${_formatCurrency(report.quantityProduced)} ${report.quantityUnit} × ${report.currency} ${_formatCurrency(report.marketPrice)} × ${report.royaltyPercentage.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.info.withAlpha(230),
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

  Widget _buildNotesSection(ProductionReport report) {
    return _buildSection(
      title: 'Notes',
      icon: Icons.note,
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            report.notes!,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildApprovalSection(ProductionReport report) {
    return _buildSection(
      title: 'Approval Details',
      icon: Icons.verified,
      children: [
        if (report.approvedBy != null)
          _buildDetailRow(
            icon: Icons.person,
            label: 'Approved/Rejected By',
            value: 'User ID: ${report.approvedBy}',
          ),
        if (report.approvedAt != null) ...[
          if (report.approvedBy != null) const Divider(),
          _buildDetailRow(
            icon: Icons.access_time,
            label: 'Approval Date',
            value: DateFormat('MMMM dd, yyyy - hh:mm a').format(report.approvedAt!),
          ),
        ],
      ],
    );
  }

  Widget _buildDatesSection(ProductionReport report) {
    return _buildSection(
      title: 'Record Information',
      icon: Icons.history,
      children: [
        _buildDetailRow(
          icon: Icons.event_available,
          label: 'Created On',
          value: DateFormat('MMMM dd, yyyy - hh:mm a').format(report.createdAt),
        ),
        if (report.updatedAt != null) ...[
          const Divider(),
          _buildDetailRow(
            icon: Icons.update,
            label: 'Last Updated',
            value: DateFormat('MMMM dd, yyyy - hh:mm a').format(report.updatedAt!),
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
    Color? valueColor,
    int maxLines = 2,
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
                  style: TextStyle(
                    fontSize: 14,
                    color: valueColor ?? Colors.black87,
                    fontWeight: valueColor != null ? FontWeight.w600 : FontWeight.normal,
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

  Widget _buildCalculationRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: FontWeight.bold,
            color: isTotal ? AppColors.success : Colors.black87,
          ),
        ),
      ],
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
              Icons.description_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Report Not Found',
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

  String _formatNumber(double number) {
    final formatter = NumberFormat('#,##0.##');
    return formatter.format(number);
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat('#,##0.00');
    return formatter.format(amount);
  }
}
