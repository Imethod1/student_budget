import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/common_widgets.dart';
import '../widgets/accessibility_widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalRemaining = ref.watch(totalRemainingProvider);
    final status = ref.watch(spendingStatusProvider);
    final weeklyRemaining = ref.watch(weeklyRemainingSpendinProvider);
    final weeklyBudget = ref.watch(calculatedWeeklyBudgetProvider);
    final categorySummaries = ref.watch(categorySummariesProvider);
    final currentUser = ref.watch(currentUserProvider);

    return Scaffold(
      body: SafeArea(
        child: _buildDashboardContent(
          context,
          totalRemaining,
          status,
          weeklyRemaining,
          weeklyBudget,
          categorySummaries,
          currentUser?.fullName.split(' ').first ?? 'Student',
          ref,
        ),
      ),
    );
  }

  Widget _buildDashboardContent(
    BuildContext context,
    double totalRemaining,
    SpendingStatus status,
    double weeklyRemaining,
    double weeklyBudget,
    Map<ExpenseCategory, CategorySummary> categorySummaries,
    String firstName,
    WidgetRef ref,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Greeting
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Good morning, ',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textMuted,
                          fontSize: 13,
                        ),
                  ),
                  TextSpan(
                    text: firstName,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                  ),
                  TextSpan(
                    text: ' 👋',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Total Balance
            Column(
              children: [
                Text(
                  'Total Remaining',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 4),
                AccessibleAmount(
                  amount: totalRemaining,
                  label: 'Total remaining balance',
                  child: Text(
                    totalRemaining.toStringAsFixed(0),
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          color: AppTheme.textPrimary,
                          height: 1,
                        ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'TZS · of ${ref.watch(currentBudgetProvider)?.spendableMoney.toStringAsFixed(0) ?? '-'} spendable',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                ),
                const SizedBox(height: 8),
                StatusBadge(status: status),
              ],
            ),

            const SizedBox(height: 16),

            // Weekly Budget Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: AppGradients.accentGradient,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'This Week\'s Budget',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppTheme.bgPrimary,
                              fontSize: 11,
                            ),
                      ),
                      const SizedBox(height: 2),
                      AccessibleAmount(
                        amount: weeklyRemaining,
                        label: 'Weekly budget remaining',
                        currency: 'TZS',
                        child: Text(
                          weeklyRemaining.toStringAsFixed(0),
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.copyWith(
                                color: AppTheme.bgPrimary,
                                fontSize: 24,
                              ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'of ${weeklyBudget.toStringAsFixed(0)} TZS remaining',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.bgPrimary.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 150,
                        child: ProgressBar(
                          progress:
                              (weeklyBudget - weeklyRemaining) / weeklyBudget,
                          color: AppTheme.bgPrimary,
                          showPercentage: false,
                        ),
                      ),
                    ],
                  ),
                  const DaysRemainingBox(daysRemaining: 4),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Alert Banners
            const AlertBanner(
              type: AlertType.warning,
              message:
                  'You\'ve spent 63% of your weekly food budget. Slow down a bit.',
            ),

            const SizedBox(height: 16),

            // Category Balances
            Text(
              'Category Balances',
              style: Theme.of(context).textTheme.titleSmall,
            ),

            const SizedBox(height: 8),

            GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1,
              ),
              itemCount: ExpenseCategory.values.length - 1, // Exclude 'other'
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                final category = ExpenseCategory.values[index];
                final summary = categorySummaries[category];
                return CategoryCard(
                  category: category,
                  remaining: summary?.remaining ?? 0,
                  total: summary?.allocated ?? 0,
                );
              },
            ),

            const SizedBox(height: 16),

            // Protected Funds shortcut
            GestureDetector(
              onTap: () => context.go('/protected-funds'),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.surface2,
                  border: Border.all(color: AppTheme.border),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    const Text('🔐', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Protected Funds',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: AppTheme.textMuted,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
