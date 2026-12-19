import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/prediction_provider.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_button.dart';
import '../../constants/app_colors.dart';

/// Fraud Detection Screen
/// Form to analyze production reports for potential fraud
class FraudDetectionScreen extends StatefulWidget {
  const FraudDetectionScreen({super.key});

  @override
  State<FraudDetectionScreen> createState() => _FraudDetectionScreenState();
}

class _FraudDetectionScreenState extends State<FraudDetectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _totalValueController = TextEditingController();
  final _expectedRoyaltyController = TextEditingController();
  final _actualRoyaltyController = TextEditingController();

  String _selectedMineralType = 'Copper';
  Map<String, dynamic>? _fraudResult;

  final List<String> _mineralTypes = ['Copper', 'Cobalt', 'Gold', 'Emerald'];

  @override
  void initState() {
    super.initState();
    // Auto-calculate values when inputs change
    _quantityController.addListener(_autoCalculate);
    _priceController.addListener(_autoCalculate);
  }

  @override
  void dispose() {
    _companyController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _totalValueController.dispose();
    _expectedRoyaltyController.dispose();
    _actualRoyaltyController.dispose();
    super.dispose();
  }

  void _autoCalculate() {
    final quantity = double.tryParse(_quantityController.text);
    final price = double.tryParse(_priceController.text);

    if (quantity != null && price != null && quantity > 0 && price > 0) {
      final totalValue = quantity * price;
      final expectedRoyalty = totalValue * 0.06; // 6% royalty rate

      _totalValueController.text = totalValue.toStringAsFixed(2);
      _expectedRoyaltyController.text = expectedRoyalty.toStringAsFixed(2);
    }
  }

  Future<void> _runFraudDetection() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<PredictionProvider>();

    final result = await provider.detectFraud(
      companyName: _companyController.text,
      mineralType: _selectedMineralType,
      quantityProduced: double.parse(_quantityController.text),
      marketPrice: double.parse(_priceController.text),
      totalValue: double.parse(_totalValueController.text),
      expectedRoyalty: double.parse(_expectedRoyaltyController.text),
      actualRoyaltyPaid: double.parse(_actualRoyaltyController.text),
    );

    if (result != null) {
      setState(() {
        _fraudResult = result;
      });
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Fraud detection failed'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _clearResults() {
    setState(() {
      _fraudResult = null;
    });
    context.read<PredictionProvider>().clearFraudAnalysis();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fraud Detection'),
        centerTitle: true,
        actions: [
          if (_fraudResult != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'New Analysis',
              onPressed: _clearResults,
            ),
        ],
      ),
      body: Consumer<PredictionProvider>(
        builder: (context, provider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Model Info Card
                _buildModelInfoCard(),

                const SizedBox(height: 20),

                // Fraud Detection Form or Results
                if (_fraudResult == null) ...[
                  _buildFraudDetectionForm(provider),
                ] else ...[
                  _buildFraudResults(),

                  const SizedBox(height: 20),

                  CustomButton(
                    text: 'New Analysis',
                    onPressed: _clearResults,
                    isOutlined: true,
                    icon: Icons.search,
                    width: double.infinity,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildModelInfoCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              AppColors.warning.withAlpha(26),
              AppColors.error.withAlpha(26),
            ],
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.security, size: 40, color: AppColors.warning),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ML Fraud Detection Model',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Text(
                  //   'Accuracy: 99.99% | Recall: 100%',
                  //   style: TextStyle(
                  //     fontSize: 12,
                  //     color: AppColors.textSecondary,
                  //   ),
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFraudDetectionForm(PredictionProvider provider) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enter Report Data for Analysis',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),

          // Company Name
          CustomTextField(
            controller: _companyController,
            label: 'Company Name',
            hint: 'e.g., Mopani Copper Mines',
            prefixIcon: Icons.business,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Required';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Mineral Type
          _buildDropdown(),

          const SizedBox(height: 16),

          // Quantity
          CustomTextField(
            controller: _quantityController,
            label: 'Quantity Produced (MT)',
            hint: 'e.g., 120.5',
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

          const SizedBox(height: 16),

          // Market Price
          CustomTextField(
            controller: _priceController,
            label: 'Market Price (USD per MT)',
            hint: 'e.g., 8500',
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

          const SizedBox(height: 16),

          // Total Value (auto-calculated)
          CustomTextField(
            controller: _totalValueController,
            label: 'Total Value (USD)',
            hint: 'Auto-calculated',
            prefixIcon: Icons.calculate,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Required';
              }
              if (double.tryParse(value) == null) {
                return 'Invalid number';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Expected Royalty (auto-calculated)
          CustomTextField(
            controller: _expectedRoyaltyController,
            label: 'Expected Royalty (USD) - 6%',
            hint: 'Auto-calculated',
            prefixIcon: Icons.account_balance,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Required';
              }
              if (double.tryParse(value) == null) {
                return 'Invalid number';
              }
              return null;
            },
          ),

          const SizedBox(height: 16),

          // Actual Royalty Paid
          CustomTextField(
            controller: _actualRoyaltyController,
            label: 'Actual Royalty Paid (USD)',
            hint: 'Enter amount paid',
            prefixIcon: Icons.payment,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Required';
              }
              if (double.tryParse(value) == null) {
                return 'Invalid number';
              }
              if (double.parse(value) < 0) {
                return 'Cannot be negative';
              }
              return null;
            },
          ),

          const SizedBox(height: 32),

          // Analyze Button
          CustomButton(
            text: 'Analyze for Fraud',
            onPressed: _runFraudDetection,
            isLoading: provider.isLoading,
            icon: Icons.search,
            width: double.infinity,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mineral Type',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedMineralType,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.diamond, color: AppColors.warning),
            filled: true,
            fillColor: AppColors.surfaceAlt,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.border),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
          items: _mineralTypes.map((type) {
            return DropdownMenuItem<String>(value: type, child: Text(type));
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedMineralType = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildFraudResults() {
    if (_fraudResult == null) return const SizedBox.shrink();

    final fraudAnalysis =
        _fraudResult!['fraud_analysis'] as Map<String, dynamic>?;
    final reportInfo = _fraudResult!['report_info'] as Map<String, dynamic>?;
    final royaltyAnalysis =
        _fraudResult!['royalty_analysis'] as Map<String, dynamic>?;
    final modelInfoData = _fraudResult!['model_info'] as Map<String, dynamic>?;

    final isFraudulent = fraudAnalysis?['is_fraudulent'] ?? false;
    final riskLevel = fraudAnalysis?['risk_level'] ?? 'low';
    final fraudProbability = fraudAnalysis?['fraud_probability'] ?? 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fraud Analysis Results',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),

        // Main Risk Card
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: _getRiskColor(riskLevel).withAlpha(77),
              width: 2,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(
                  isFraudulent ? Icons.warning_amber : Icons.check_circle,
                  size: 48,
                  color: _getRiskColor(riskLevel),
                ),
                const SizedBox(height: 12),
                Text(
                  isFraudulent
                      ? 'POTENTIAL FRAUD DETECTED'
                      : 'NO FRAUD DETECTED',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _getRiskColor(riskLevel),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _getRiskColor(riskLevel).withAlpha(26),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Risk Level: ${riskLevel.toUpperCase()}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _getRiskColor(riskLevel),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Fraud Probability: ${(fraudProbability * 100).toStringAsFixed(2)}%',
                  style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Recommendation Card
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: _getRiskColor(riskLevel).withAlpha(13),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.recommend, color: _getRiskColor(riskLevel)),
                    const SizedBox(width: 8),
                    const Text(
                      'Recommendation',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  fraudAnalysis?['recommendation'] ?? 'Review manually',
                  style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Risk Factors Card
        Card(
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
                    Icon(Icons.flag, color: AppColors.warning),
                    const SizedBox(width: 8),
                    const Text(
                      'Risk Factors',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...((fraudAnalysis?['risk_factors'] as List?) ?? []).map((
                  factor,
                ) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.arrow_right,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            factor.toString(),
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Royalty Analysis Card
        if (royaltyAnalysis != null)
          Card(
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
                      Icon(Icons.account_balance, color: AppColors.info),
                      const SizedBox(width: 8),
                      const Text(
                        'Royalty Analysis',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildResultRow(
                    'Expected Royalty',
                    '\$${_formatCurrency(royaltyAnalysis['expected_royalty_usd'])}',
                  ),
                  const Divider(),
                  _buildResultRow(
                    'Actual Paid',
                    '\$${_formatCurrency(royaltyAnalysis['actual_royalty_paid_usd'])}',
                  ),
                  const Divider(),
                  _buildResultRow(
                    'Shortfall',
                    '\$${_formatCurrency(royaltyAnalysis['shortfall_usd'])}',
                    valueColor: (royaltyAnalysis['shortfall_usd'] ?? 0) > 0
                        ? AppColors.error
                        : AppColors.success,
                  ),
                  const Divider(),
                  _buildResultRow(
                    'Compliance Rate',
                    '${((royaltyAnalysis['payment_compliance_rate'] ?? 0) * 100).toStringAsFixed(2)}%',
                  ),
                ],
              ),
            ),
          ),

        const SizedBox(height: 16),

        // Model Info
        Card(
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
                    Icon(Icons.info_outline, color: AppColors.info, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Model Information',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildResultRow('Model', modelInfoData?['model'] ?? 'N/A'),
                const Divider(),
                _buildResultRow(
                  'Accuracy',
                  modelInfoData?['accuracy'] ?? 'N/A',
                ),
                const Divider(),
                _buildResultRow('Recall', modelInfoData?['recall'] ?? 'N/A'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'critical':
        return Colors.red.shade900;
      case 'high':
        return AppColors.error;
      case 'medium':
        return AppColors.warning;
      case 'low':
        return AppColors.success;
      default:
        return AppColors.info;
    }
  }

  String _formatCurrency(dynamic amount) {
    final formatter = NumberFormat('#,##0.00');
    if (amount is num) {
      return formatter.format(amount);
    }
    return '0.00';
  }
}
