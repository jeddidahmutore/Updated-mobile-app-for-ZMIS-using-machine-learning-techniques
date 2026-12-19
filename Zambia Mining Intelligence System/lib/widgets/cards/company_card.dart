import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/company.dart';
import '../../constants/app_colors.dart';

/// Company Card Widget
/// Displays company information in a list item
class CompanyCard extends StatelessWidget {
  final Company company;
  final VoidCallback? onTap;

  const CompanyCard({
    super.key,
    required this.company,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children:[
              // Header Row: Company Name and Status Badge
              Row(
                children: [
                  Expanded(
                    child: Text(
                      company.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildStatusBadge(),
                ],
              ),
              const SizedBox(height: 8),

              // Registration Number
              _buildInfoRow(
                icon: Icons.badge_outlined,
                label: 'Reg #',
                value: company.registrationNumber,
              ),
              const SizedBox(height: 6),

              // Contact Email
              if (company.contactEmail != null) ...[
                _buildInfoRow(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: company.contactEmail!,
                ),
                const SizedBox(height: 6),
              ],

              // Contact Phone
              if (company.contactPhone != null) ...[
                _buildInfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: company.contactPhone!,
                ),
                const SizedBox(height: 6),
              ],

              // Address
              if (company.address != null) ...[
                _buildInfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Address',
                  value: company.address!,
                  maxLines: 2,
                ),
                const SizedBox(height: 6),
              ],

              // Created Date
              _buildInfoRow(
                icon: Icons.calendar_today_outlined,
                label: 'Created',
                value: DateFormat('MMM dd, yyyy').format(company.createdAt),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build status badge
  Widget _buildStatusBadge() {
    Color badgeColor;
    IconData badgeIcon;

    if (company.isActive) {
      badgeColor = AppColors.success;
      badgeIcon = Icons.check_circle;
    } else if (company.isSuspended) {
      badgeColor = AppColors.warning;
      badgeIcon = Icons.pause_circle;
    } else {
      badgeColor = AppColors.error;
      badgeIcon = Icons.cancel;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withAlpha(51),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: badgeColor.withAlpha(102), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            badgeIcon,
            size: 14,
            color: badgeColor,
          ),
          const SizedBox(width: 4),
          Text(
            company.status.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: badgeColor,
            ),
          ),
        ],
      ),
    );
  }

  /// Build info row
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    int maxLines = 1,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: const TextStyle(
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
}
