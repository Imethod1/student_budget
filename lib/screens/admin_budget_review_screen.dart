import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../providers/providers.dart';
import '../widgets/common_widgets.dart';
import '../models/models.dart';

class AdminBudgetReviewScreen extends ConsumerStatefulWidget {
  const AdminBudgetReviewScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminBudgetReviewScreen> createState() =>
      _AdminBudgetReviewScreenState();
}

class _AdminBudgetReviewScreenState
    extends ConsumerState<AdminBudgetReviewScreen> {
  @override
  Widget build(BuildContext context) {
    final budget = ref.watch(currentBudgetProvider);
    final expenses = ref.watch(allExpensesProvider);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Budget Review'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: budget == null
          ? const Center(child: Text('No active budget found'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AlertBanner(
                    message:
                        'Showing your own budget. User-scoped review requires a backend endpoint.',
                    type: AlertType.info,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  // Budget Overview Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Budget Overview',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _buildInfoRow('Total Allocation',
                            '${budget.totalMoney.toStringAsFixed(0)} TZS'),
                        _buildInfoRow(
                            'Duration', '${budget.durationWeeks} weeks'),
                        _buildInfoRow(
                          'Period',
                          '${budget.startDate.toLocal().toString().split(' ')[0]} → ${budget.endDate.toLocal().toString().split(' ')[0]}',
                        ),
                        _buildInfoRow(
                            'Status',
                            budget.isFeasible
                                ? 'Feasible'
                                : 'Needs adjustment'),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Protected Funds
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Protected Funds',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _buildProtectedRow(
                          'Savings Fund',
                          budget.savingsTotal,
                          budget.savingsRate,
                          AppTheme.accent,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _buildProtectedRow(
                          'Emergency Reserve',
                          budget.emergencyTotal,
                          budget.emergencyRate,
                          AppTheme.warn,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _buildInfoRow(
                          'Total Protected',
                          '${(budget.savingsTotal + budget.emergencyTotal).toStringAsFixed(0)} TZS',
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Spending Allocation
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Spendable Money',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _buildInfoRow(
                          'Total Spendable',
                          '${budget.spendableMoney.toStringAsFixed(0)} TZS',
                        ),
                        _buildInfoRow(
                          'Weekly Budget',
                          '${budget.weeklyBudget.toStringAsFixed(0)} TZS/week',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Expense Summary
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Expense Summary',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _buildInfoRow('Total Expenses',
                            '${expenses.fold(0.0, (sum, e) => sum + e.amount).toStringAsFixed(0)} TZS'),
                        _buildInfoRow(
                            'Number of Expenses', '${expenses.length}'),
                        _buildInfoRow(
                          'Categories Used',
                          '${expenses.map((e) => e.category).toSet().length}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Future Income (if configured)
                  if (budget.futureIncomeAmount != null &&
                      budget.futureIncomeAmount! > 0)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: AppTheme.accent),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Future Income Configured',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(color: AppTheme.accent),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _buildInfoRow(
                            'Amount',
                            '${budget.futureIncomeAmount?.toStringAsFixed(0)} TZS',
                          ),
                          _buildInfoRow(
                            'Expected Week',
                            '${budget.futureIncomeWeek}',
                          ),
                          _buildInfoRow(
                            'Certainty',
                            '${budget.futureIncomeCertainty}',
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textMuted,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
              color: isBold ? AppTheme.textPrimary : AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProtectedRow(
    String label,
    double amount,
    double rate,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style:
                    const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
            Text(
              '${amount.toStringAsFixed(0)} TZS (${(rate * 100).toStringAsFixed(0)}%)',
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: rate / 0.15, // Scale to max 15%
            minHeight: 6,
            backgroundColor: AppTheme.border,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}
