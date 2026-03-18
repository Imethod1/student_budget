import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../providers/providers.dart';
import '../screens/emergency_withdrawal_screen.dart';
import '../widgets/common_widgets.dart';

class ProtectedFundsScreen extends ConsumerWidget {
  const ProtectedFundsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budget = ref.watch(currentBudgetProvider);
    final canWithdraw = ref.watch(canWithdrawFromEmergencyProvider);
    final emergencyHeadroom = ref.watch(emergencyFundHeadroomProvider);
    final withdrawalsAsync = ref.watch(emergencyWithdrawalsProvider);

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
    final hasCarryover = budget.savingsCarriedForward > 0 ||
      budget.emergencyCarriedForward > 0 ||
      budget.totalEmergencyWithdrawals > 0;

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
                        Icon(
                          Icons.lock_outline,
                          size: 16,
                          color: AppTheme.accent,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Savings stays protected. Emergency funds can be withdrawn only from available headroom above your floor.',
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

                  if (hasCarryover) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.surface2,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Carry-Forward Snapshot',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const SizedBox(height: 8),
                          if (budget.savingsCarriedForward > 0)
                            _buildSummaryRow(
                              context,
                              'Savings carried in',
                              budget.savingsCarriedForward.toStringAsFixed(0),
                              AppTheme.accent,
                            ),
                          if (budget.emergencyCarriedForward > 0)
                            _buildSummaryRow(
                              context,
                              'Emergency carried in',
                              budget.emergencyCarriedForward.toStringAsFixed(0),
                              AppTheme.warn,
                            ),
                          if (budget.totalEmergencyWithdrawals > 0)
                            _buildSummaryRow(
                              context,
                              'Previous emergency withdrawals',
                              budget.totalEmergencyWithdrawals.toStringAsFixed(0),
                              AppTheme.textMuted,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Emergency Reserve Card
                  ProtectedFundsCard(
                    title: 'Emergency Reserve',
                    icon: Icons.shield_outlined,
                    amount: emergencyAmount,
                    floor: budget.emergencyFloor,
                    totalBudget: budget.totalMoney,
                    accentColor: AppTheme.warn,
                    bgColor: AppTheme.warn.withAlpha(20),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // Emergency Withdrawal CTA (if headroom available)
                  if (canWithdraw)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.warn.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.warn.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.emergency_outlined,
                                size: 16,
                                color: AppTheme.warn,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Emergency funds available',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppTheme.warn,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Headroom: ${emergencyHeadroom.toStringAsFixed(0)} TZS above floor',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.textMuted,
                                      fontSize: 11,
                                    ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.emergency, size: 16),
                              label: const Text('Request Withdrawal'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.warn,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                              ),
                              onPressed: () {
                                showEmergencyWithdrawalDialog(
                                  context: context,
                                  maxAmount: emergencyHeadroom,
                                  onSuccess: () {
                                    ref.invalidate(
                                        emergencyWithdrawalsProvider);
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: AppSpacing.md),

                  // Savings Card
                  ProtectedFundsCard(
                    title: 'Savings',
                    icon: Icons.savings_outlined,
                    amount: savingsAmount,
                    floor: budget.savingsFloor,
                    totalBudget: budget.totalMoney,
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
                        Row(
                          children: [
                            const Icon(
                              Icons.rule_folder_outlined,
                              size: 16,
                              color: AppTheme.textMuted,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Protection Rules',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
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

                  // Emergency withdrawal audit trail
                  Text(
                    'Emergency Withdrawals',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: withdrawalsAsync.when(
                      data: (withdrawals) {
                        if (withdrawals.isEmpty) {
                          return Text(
                            'No emergency withdrawals recorded.',
                            style: Theme.of(context).textTheme.bodySmall,
                          );
                        }

                        final recent = withdrawals.take(3).toList();
                        return Column(
                          children: recent
                              .map(
                                (w) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.history,
                                        size: 14,
                                        color: AppTheme.textMuted,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              w.reason.label,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelMedium,
                                            ),
                                            Text(
                                              _formatTimestamp(w.withdrawnAt),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: AppTheme.textMuted,
                                                    fontSize: 11,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '-${w.amount.toStringAsFixed(0)} TZS',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelMedium
                                            ?.copyWith(
                                              color: AppTheme.danger,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      },
                      loading: () => const Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      error: (_, __) => Text(
                        'Could not load withdrawal history.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textMuted,
                            ),
                      ),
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

  String _formatTimestamp(DateTime dateTime) {
    final local = dateTime.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }
}
