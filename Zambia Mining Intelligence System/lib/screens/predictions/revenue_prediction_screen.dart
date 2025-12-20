import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/prediction_provider.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_button.dart';
import '../../constants/app_colors.dart';

/// Revenue Prediction Screen
/// Form to input data and view ML revenue predictions
class RevenuePredictionScreen extends StatefulWidget {
  const RevenuePredictionScreen({super.key});

  @override
  State<RevenuePredictionScreen> createState() =>
      _RevenuePredictionScreenState();
}

class _RevenuePredictionScreenState extends State<RevenuePredictionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _periodController = TextEditingController(text: '30');

  String _selectedMineralType = 'Copper';
  Map<String, dynamic>? _predictionResult;

  final List<String> _mineralTypes = ['Copper', 'Cobalt', 'Gold', 'Emerald'];

  @override
  void dispose() {
    _companyController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _periodController.dispose();
    super.dispose();
  }

  Future<void> _runPrediction() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<PredictionProvider>();

    final result = await provider.predictRevenue(
      companyName: _companyController.text,
      mineralType: _selectedMineralType,
      quantityProduced: double.parse(_quantityController.text),
      marketPrice: double.parse(_priceController.text),
      predictionPeriod: int.parse(_periodController.text),
    );

    if (result != null) {
      setState(() {
        _predictionResult = result;
      });
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Prediction failed'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _clearResults() {
    setState(() {
      _predictionResult = null;
    });
    context.read<PredictionProvider>().clearPrediction();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Revenue Prediction'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (_predictionResult != null)
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Clear Results',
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

                // Prediction Form
                if (_predictionResult == null) ...[
                  _buildPredictionForm(provider),
                ] else ...[
                  // Results
                  _buildPredictionResults(),

                  const SizedBox(height: 20),

                  // New Prediction Button
                  CustomButton(
                    text: 'New Prediction',
                    onPressed: _clearResults,
                    isOutlined: true,
                    icon: Icons.add,
                    width: double.infinity,
                  ),

                  const SizedBox(height: 12),

                  // Fraud Detection Button
                  CustomButton(
                    text: 'Run Fraud Detection',
                    onPressed: () {
                      Navigator.pushNamed(context, '/predictions/fraud');
                    },
                    isOutlined: true,
                    icon: Icons.security,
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
              AppColors.primary.withAlpha(26),
              AppColors.success.withAlpha(26),
            ],
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.psychology, size: 40, color: AppColors.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ML Revenue Prediction Model',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Text(
                  //   'Accuracy: 99.9993% | Error: \$523',
                  //   style: TextStyle(
                  //     fontSize: 12,
                  //     color: Colors.grey.shade700,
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

  Widget _buildPredictionForm(PredictionProvider provider) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enter Prediction Parameters',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),

          // Company Name
          CustomTextField(
            controller: _companyController,
            label: 'Company Name',
            hint: 'e.g., Kansanshi Mining',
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
            hint: 'e.g., 250.5',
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

          // Prediction Period
          CustomTextField(
            controller: _periodController,
            label: 'Prediction Period (Days)',
            hint: '1-365',
            prefixIcon: Icons.calendar_today,
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Required';
              }
              final period = int.tryParse(value);
              if (period == null) {
                return 'Invalid number';
              }
              if (period <= 0 || period > 365) {
                return '1-365 days';
              }
              return null;
            },
          ),

          const SizedBox(height: 32),

          // Predict Button
          CustomButton(
            text: 'Run Prediction',
            onPressed: _runPrediction,
            isLoading: provider.isLoading,
            icon: Icons.analytics,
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
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedMineralType,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.diamond, color: AppColors.primary),
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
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

  Widget _buildPredictionResults() {
    if (_predictionResult == null) return const SizedBox.shrink();

    final prediction =
        _predictionResult!['prediction'] as Map<String, dynamic>?;
    final input = _predictionResult!['input'] as Map<String, dynamic>?;
    final modelInfoData =
        _predictionResult!['model_info'] as Map<String, dynamic>?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Prediction Results',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),

        // Main Result Card
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppColors.success.withAlpha(77), width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(Icons.trending_up, size: 48, color: AppColors.success),
                const SizedBox(height: 12),
                const Text(
                  'Predicted Total Revenue',
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),
                const SizedBox(height: 8),
                Text(
                  '\$${_formatCurrency(prediction?['total_revenue_usd'] ?? 0)}',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'For ${input?['prediction_period_days'] ?? 30} days',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Details Card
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
                const Text(
                  'Breakdown',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                _buildResultRow(
                  'Daily Revenue',
                  '\$${_formatCurrency(prediction?['daily_revenue_usd'] ?? 0)}',
                ),
                const Divider(),
                _buildResultRow(
                  'Confidence Score',
                  '${((prediction?['confidence_score'] ?? 0) * 100).toStringAsFixed(2)}%',
                ),
                const Divider(),
                _buildResultRow(
                  'Company',
                  _predictionResult!['company_name'] ?? 'N/A',
                ),
                const Divider(),
                _buildResultRow(
                  'Mineral Type',
                  _predictionResult!['mineral_type'] ?? 'N/A',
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
                        color: Colors.black87,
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
                _buildResultRow(
                  'Avg Error',
                  modelInfoData?['average_error'] ?? 'N/A',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(dynamic amount) {
    final formatter = NumberFormat('#,##0.00');
    if (amount is num) {
      return formatter.format(amount);
    }
    return '0.00';
  }
}
