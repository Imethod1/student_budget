import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/theme.dart';
import '../providers/providers.dart';
import '../services/budget_service.dart';

class FutureIncomeScreen extends ConsumerStatefulWidget {
  const FutureIncomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<FutureIncomeScreen> createState() => _FutureIncomeScreenState();
}

class _FutureIncomeScreenState extends ConsumerState<FutureIncomeScreen> {
  late TextEditingController _amountController;
  int? _selectedWeek;

  bool _initialized = false;
  bool _hasFutureIncome = false;
  bool _isSaving = false;
  String _certainty = 'somewhat';

  static const _certaintyOptions = <String, String>{
    'very': 'Very Certain',
    'somewhat': 'Somewhat Certain',
    'planning': 'Just Planning',
  };

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _initializeFromBudget() {
    if (_initialized) return;
    final budget = ref.read(currentBudgetProvider);
    if (budget == null) return;

    final amount = budget.futureIncomeAmount;
    final week = budget.futureIncomeWeek;

    _hasFutureIncome = amount != null && amount > 0;
    if (_hasFutureIncome) {
      _amountController.text = amount!.toStringAsFixed(0);
      _selectedWeek = week ?? 1;
      _certainty = budget.futureIncomeCertainty ?? 'somewhat';
    } else {
      _selectedWeek = 1;
    }

    _initialized = true;
  }

  Future<void> _save() async {
    final budget = ref.read(currentBudgetProvider);
    if (budget == null) return;

    double? amount;
    int? week;
    String? certainty;

    if (_hasFutureIncome) {
      amount =
          double.tryParse(_amountController.text.replaceAll(',', '').trim());
      week = _selectedWeek;
      certainty = _certainty;

      if (amount == null || amount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enter a valid future income amount.'),
            backgroundColor: AppTheme.danger,
          ),
        );
        return;
      }

      if (week == null || week < 1 || week > budget.durationWeeks) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Week must be between 1 and ${budget.durationWeeks}.',
            ),
            backgroundColor: AppTheme.danger,
          ),
        );
        return;
      }
    }

    setState(() => _isSaving = true);

    try {
      await BudgetService.instance.updateBudget(
        budgetId: budget.id,
        updates: {
          'future_income': _hasFutureIncome ? amount : null,
          'future_income_week': _hasFutureIncome ? week : null,
          'future_income_certainty': _hasFutureIncome ? certainty : null,
        },
      );

      ref.invalidate(currentBudgetNotifierProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Future income settings saved.'),
          backgroundColor: AppTheme.accent,
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save future income: $e'),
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
        appBar: AppBar(title: const Text('Future Income')),
        body: const Center(child: Text('No active budget found.')),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(title: const Text('Future Income')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Plan expected income arriving during this budget period.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppTheme.textMuted),
              ),
              const SizedBox(height: AppSpacing.lg),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('I expect additional income'),
                subtitle:
                    const Text('Enable to include future money in planning.'),
                value: _hasFutureIncome,
                activeThumbColor: AppTheme.accent,
                onChanged: (value) => setState(() => _hasFutureIncome = value),
              ),
              const SizedBox(height: AppSpacing.md),
              if (_hasFutureIncome) ...[
                _buildField(
                  context: context,
                  label: 'Expected Amount (TZS)',
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Expected Week',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                DropdownButtonFormField<int>(
                  initialValue: _selectedWeek,
                  items: List.generate(
                    budget.durationWeeks,
                    (index) {
                      final week = index + 1;
                      return DropdownMenuItem<int>(
                        value: week,
                        child: Text('Week $week'),
                      );
                    },
                  ),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _selectedWeek = value);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Certainty',
                    style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: AppSpacing.xs),
                DropdownButtonFormField<String>(
                  initialValue: _certainty,
                  items: _certaintyOptions.entries
                      .map(
                        (entry) => DropdownMenuItem<String>(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _certainty = value);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Text(
                    'The expected amount will be considered in solution planning and feasibility options.',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppTheme.textMuted),
                  ),
                ),
              ],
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
                      : const Text('Save Future Income'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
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
        ),
      ],
    );
  }
}
