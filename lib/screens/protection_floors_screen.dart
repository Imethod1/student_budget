import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/theme.dart';
import '../providers/providers.dart';
import '../services/budget_service.dart';

class ProtectionFloorsScreen extends ConsumerStatefulWidget {
  const ProtectionFloorsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProtectionFloorsScreen> createState() =>
      _ProtectionFloorsScreenState();
}

class _ProtectionFloorsScreenState
    extends ConsumerState<ProtectionFloorsScreen> {
  bool _initialized = false;
  bool _isSaving = false;

  double _savingsFloor = 0;
  double _emergencyFloor = 0;

  void _initializeFromBudget() {
    if (_initialized) return;
    final budget = ref.read(currentBudgetProvider);
    if (budget == null) return;

    _savingsFloor = budget.savingsFloor.clamp(0, budget.savingsTotal);
    _emergencyFloor = budget.emergencyFloor.clamp(0, budget.emergencyTotal);
    _initialized = true;
  }

  Future<void> _save() async {
    final budget = ref.read(currentBudgetProvider);
    if (budget == null) return;

    if (_savingsFloor > budget.savingsTotal ||
        _emergencyFloor > budget.emergencyTotal) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Floors cannot exceed protected totals.'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await BudgetService.instance.updateBudget(
        budgetId: budget.id,
        updates: {
          'min_savings': _savingsFloor,
          'min_emergency_fund': _emergencyFloor,
        },
      );

      ref.invalidate(currentBudgetNotifierProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Protection floors updated successfully.'),
          backgroundColor: AppTheme.accent,
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update protection floors: $e'),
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
        appBar: AppBar(title: const Text('Protection Floors')),
        body: const Center(child: Text('No active budget found.')),
      );
    }

    final savingsHeadroom = ((budget.savingsTotal - _savingsFloor)
        .clamp(0, double.infinity)
        .toDouble());
    final emergencyHeadroom = ((budget.emergencyTotal - _emergencyFloor)
        .clamp(0, double.infinity)
        .toDouble());

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(title: const Text('Protection Floors')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Set minimum protected amounts that solution flows cannot automatically reduce.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppTheme.textMuted),
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildFloorCard(
                context: context,
                title: 'Savings Floor',
                color: AppTheme.accent,
                value: _savingsFloor,
                max: budget.savingsTotal,
                onChanged: (v) => setState(() => _savingsFloor = v),
              ),
              const SizedBox(height: AppSpacing.md),
              _buildFloorCard(
                context: context,
                title: 'Emergency Floor',
                color: AppTheme.warn,
                value: _emergencyFloor,
                max: budget.emergencyTotal,
                onChanged: (v) => setState(() => _emergencyFloor = v),
              ),
              const SizedBox(height: AppSpacing.xl),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Available Headroom',
                        style: Theme.of(context).textTheme.labelSmall),
                    const SizedBox(height: AppSpacing.sm),
                    _row('Savings headroom', savingsHeadroom),
                    _row('Emergency headroom', emergencyHeadroom),
                    _row(
                        'Total releasable', savingsHeadroom + emergencyHeadroom,
                        isBold: true),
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
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Protection Floors'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloorCard({
    required BuildContext context,
    required String title,
    required Color color,
    required double value,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    final safeMax = max <= 0 ? 1.0 : max;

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
                '${value.toStringAsFixed(0)} TZS',
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(color: color),
              ),
            ],
          ),
          Slider(
            value: value.clamp(0, safeMax).toDouble(),
            min: 0,
            max: safeMax,
            divisions: 100,
            activeColor: color,
            onChanged: max <= 0 ? null : onChanged,
          ),
          Text(
            'Max available: ${max.toStringAsFixed(0)} TZS',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, double amount, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            '${amount.toStringAsFixed(0)} TZS',
            style: TextStyle(
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
