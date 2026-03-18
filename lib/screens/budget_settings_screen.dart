import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/theme.dart';
import '../providers/providers.dart';
import '../services/budget_service.dart';

class BudgetSettingsScreen extends ConsumerStatefulWidget {
  const BudgetSettingsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<BudgetSettingsScreen> createState() =>
      _BudgetSettingsScreenState();
}

class _BudgetSettingsScreenState extends ConsumerState<BudgetSettingsScreen> {
  late TextEditingController _totalMoneyController;
  late TextEditingController _durationWeeksController;

  bool _initialized = false;
  bool _isSaving = false;

  double _savingsRate = 0.05;
  double _emergencyRate = 0.10;

  @override
  void initState() {
    super.initState();
    _totalMoneyController = TextEditingController();
    _durationWeeksController = TextEditingController();
  }

  @override
  void dispose() {
    _totalMoneyController.dispose();
    _durationWeeksController.dispose();
    super.dispose();
  }

  void _initializeFromBudget() {
    if (_initialized) return;
    final budget = ref.read(currentBudgetProvider);
    if (budget == null) return;

    _totalMoneyController.text = budget.totalMoney.toStringAsFixed(0);
    _durationWeeksController.text = budget.durationWeeks.toString();
    _savingsRate = budget.savingsRate;
    _emergencyRate = budget.emergencyRate;

    _initialized = true;
  }

  double _parseTotalMoney() {
    return double.tryParse(
            _totalMoneyController.text.trim().replaceAll(',', '')) ??
        0;
  }

  int _parseDurationWeeks() {
    return int.tryParse(_durationWeeksController.text.trim()) ?? 0;
  }

  Future<void> _save() async {
    final budget = ref.read(currentBudgetProvider);
    if (budget == null) return;

    final totalMoney = _parseTotalMoney();
    final durationWeeks = _parseDurationWeeks();

    if (totalMoney <= 0 || durationWeeks <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid total money and duration.'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    if (_savingsRate + _emergencyRate > 0.25) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Savings + Emergency is too high. Keep combined protection at 25% or less.'),
          backgroundColor: AppTheme.warn,
        ),
      );
      return;
    }

    final savingsFund = totalMoney * _savingsRate;
    final emergencyFund = totalMoney * _emergencyRate;

    setState(() => _isSaving = true);

    try {
      await BudgetService.instance.updateBudget(
        budgetId: budget.id,
        updates: {
          'total_money': totalMoney,
          'duration_weeks': durationWeeks,
          'savings_fund': savingsFund,
          'emergency_fund': emergencyFund,
        },
      );

      ref.invalidate(currentBudgetNotifierProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Budget settings updated successfully.'),
          backgroundColor: AppTheme.accent,
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update budget settings: $e'),
          backgroundColor: AppTheme.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final budget = ref.watch(currentBudgetProvider);
    _initializeFromBudget();

    if (budget == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Budget Settings')),
        body: const Center(
          child: Text('No active budget found.'),
        ),
      );
    }

    final totalMoney = _parseTotalMoney();
    final durationWeeks = _parseDurationWeeks();
    final savingsFund = totalMoney * _savingsRate;
    final emergencyFund = totalMoney * _emergencyRate;
    final spendable = totalMoney - savingsFund - emergencyFund;
    final weeklyBudget = durationWeeks > 0 ? spendable / durationWeeks : 0.0;

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Budget Settings'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Adjust your budget baseline and protection rates.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppTheme.textMuted),
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildLabeledField(
                context: context,
                label: 'Total Money (TZS)',
                controller: _totalMoneyController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppSpacing.md),
              _buildLabeledField(
                context: context,
                label: 'Duration (Weeks)',
                controller: _durationWeeksController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppSpacing.xl),
              _buildRateSlider(
                context: context,
                title: 'Savings Rate',
                value: _savingsRate,
                min: 0,
                max: 0.10,
                onChanged: (value) => setState(() => _savingsRate = value),
                color: AppTheme.accent,
              ),
              const SizedBox(height: AppSpacing.md),
              _buildRateSlider(
                context: context,
                title: 'Emergency Rate',
                value: _emergencyRate,
                min: 0,
                max: 0.15,
                onChanged: (value) => setState(() => _emergencyRate = value),
                color: AppTheme.warn,
              ),
              const SizedBox(height: AppSpacing.xl),
              if (_savingsRate + _emergencyRate > 0.20)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppTheme.warn.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: AppTheme.warn.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    'High protection rates reduce spendable money and may make feasibility harder.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Live Preview',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _previewRow('Savings Fund', savingsFund),
                    _previewRow('Emergency Fund', emergencyFund),
                    _previewRow('Spendable Money', spendable),
                    _previewRow('Weekly Budget', weeklyBudget, isBold: true),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Budget Settings'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabeledField({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    required TextInputType keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildRateSlider({
    required BuildContext context,
    required String title,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: Theme.of(context).textTheme.labelSmall),
              Text(
                '${(value * 100).toStringAsFixed(1)}%',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(color: color),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: ((max - min) * 100).round(),
            activeColor: color,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _previewRow(String label, double value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            '${value.toStringAsFixed(0)} TZS',
            style: TextStyle(
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
