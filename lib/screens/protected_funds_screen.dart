import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../providers/providers.dart';
import '../widgets/common_widgets.dart';

class ProtectedFundsScreen extends ConsumerWidget {
  const ProtectedFundsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budget = ref.watch(currentBudgetProvider);

    if (budget == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Protected Funds')),
        body: const Center(child: Text('No budget set')),
      );
    }

    final emergencyAmount = budget.emergencyTotal;
    final savingsAmount = budget.savingsTotal;
    final totalProtected = emergencyAmount + savingsAmount;
    final spendable = budget.totalMoney - totalProtected;

    return Scaffold(
        backgroundColor: AppTheme.bgPrimary,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Inline title
                  Text(
                    'Protected Funds',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontFamily: 'Fraunces',
                          fontWeight: FontWeight.w700,
                        ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Info Banner
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppTheme.accent.withValues(alpha: 0.3)),
                    ),
                    child: const Row(
                      children: [
                        Text('🔒', style: TextStyle(fontSize: 16)),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Protection funds can only be adjusted manually from Budget Settings',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textMuted,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Emergency Reserve Card
                  ProtectedFundsCard(
                    title: 'Emergency Reserve',
                    emoji: '🛡️',
                    amount: emergencyAmount,
                    floor: budget.emergencyFloor,
                    accentColor: AppTheme.warn,
                    bgColor: AppTheme.warn.withAlpha(20),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // Savings Card
                  ProtectedFundsCard(
                    title: 'Savings',
                    emoji: '📎',
                    amount: savingsAmount,
                    floor: budget.savingsFloor,
                    accentColor: AppTheme.accent,
                    bgColor: AppTheme.accent.withAlpha(20),
                  ),

                  const SizedBox(height: 32),

                  // Summary Table
                  Text(
                    'Breakdown',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),

                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      children: [
                        _buildSummaryRow(
                          context,
                          'Total Budget',
                          budget.totalMoney.toStringAsFixed(0),
                          AppTheme.textPrimary,
                        ),
                        const Divider(color: AppTheme.border, height: 16),
                        _buildSummaryRow(
                          context,
                          'Emergency Reserve (10%)',
                          emergencyAmount.toStringAsFixed(0),
                          AppTheme.warn,
                        ),
                        const Divider(color: AppTheme.border, height: 16),
                        _buildSummaryRow(
                          context,
                          'Savings (5%)',
                          savingsAmount.toStringAsFixed(0),
                          AppTheme.accent,
                        ),
                        const Divider(color: AppTheme.border, height: 16),
                        _buildSummaryRow(
                          context,
                          'Total Protected',
                          totalProtected.toStringAsFixed(0),
                          AppTheme.textMuted,
                          isBold: true,
                        ),
                        const Divider(color: AppTheme.border, height: 16),
                        _buildSummaryRow(
                          context,
                          'Available for Spending',
                          spendable.toStringAsFixed(0),
                          AppTheme.accent,
                          isBold: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Protection Rules
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '📋 Protection Rules',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          '• Emergency Reserve cannot be spent on regular expenses\n'
                          '• Savings are locked for end-of-semester goals\n'
                          '• Both floors are protected—they cannot be reduced below minimum\n'
                          '• To adjust floors, edit your budget setup',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Edit Budget Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                            color: AppTheme.accent, width: 1.5),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        context.push('/budget-settings');
                      },
                      child: Text(
                        'Edit Budget Setup',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppTheme.accent,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ));
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String value,
    Color valueColor, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: isBold ? FontWeight.w700 : FontWeight.normal,
              ),
        ),
        Text(
          '$value TZS',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: valueColor,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
