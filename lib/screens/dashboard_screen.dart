import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/variance_analyzer.dart';
import '../widgets/common_widgets.dart';
import '../widgets/accessibility_widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budget = ref.watch(currentBudgetProvider);
    final totalRemaining = ref.watch(totalRemainingProvider);
    final status = ref.watch(spendingStatusProvider);
    final weeklyRemaining = ref.watch(weeklyRemainingSpendinProvider);
    final weeklyBudget = ref.watch(calculatedWeeklyBudgetProvider);
    final weeklySpent = ref.watch(currentWeekExpensesProvider);
    final currentWeek = ref.watch(currentWeekNumberProvider);
    final categorySummaries = ref.watch(categorySummariesProvider);
    final currentUser = ref.watch(currentUserProvider);
    final weeklyUsageRatio =
        weeklyBudget > 0 ? (weeklySpent / weeklyBudget) : 0.0;
    final daysRemaining = _calculateDaysRemainingInCurrentWeek(
      budget,
      currentWeek,
    );

    return Scaffold(
      body: SafeArea(
        child: _buildDashboardContent(
          context,
          totalRemaining,
          status,
          weeklyRemaining,
          weeklyBudget,
          categorySummaries,
          _greetingForNow(),
          currentUser?.fullName.split(' ').first ?? 'Student',
          daysRemaining,
          weeklyUsageRatio,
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
    String greeting,
    String firstName,
    int daysRemaining,
    double weeklyUsageRatio,
    WidgetRef ref,
  ) {
    final budget = ref.watch(currentBudgetProvider);
    final periodStatus = ref.watch(budgetPeriodStatusProvider);
    final emergencyAvailable = ref.watch(availableEmergencyFundProvider);
    final weeklyTransitionSummary = ref.watch(weeklyTransitionSummaryProvider);
    final recommendations = ref.watch(budgetAdjustmentRecommendationsProvider);

    final usedProgress = weeklyBudget > 0
        ? ((weeklyBudget - weeklyRemaining) / weeklyBudget)
        : 0.0;
    final subtitle = weeklyRemaining >= 0
        ? 'of ${weeklyBudget.toStringAsFixed(0)} TZS remaining'
        : 'Exceeded by ${(-weeklyRemaining).toStringAsFixed(0)} TZS';
    final protectedTotal = budget == null
        ? null
        : (budget.savingsTotal + budget.emergencyTotal).toStringAsFixed(0);
    final weeklyAlert = _buildWeeklyAlert(
        weeklyBudget: weeklyBudget,
        weeklyRemaining: weeklyRemaining,
        weeklyUsageRatio: weeklyUsageRatio);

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
                    text: '$greeting, ',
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
                ],
              ),
            ),

            if (periodStatus != null && budget != null) ...[
              const SizedBox(height: 12),
              _buildPeriodStatusCard(
                context,
                budget,
                periodStatus,
                emergencyAvailable,
                totalRemaining,
                recommendations,
              ),
            ],

            if (weeklyTransitionSummary != null && budget != null) ...[
              const SizedBox(height: 12),
              _buildWeeklyTransitionBanner(
                context,
                ref,
                budget.id,
                weeklyTransitionSummary,
              ),
            ],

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
                  'TZS · of ${budget?.spendableMoney.toStringAsFixed(0) ?? '-'} spendable${protectedTotal != null ? ' · $protectedTotal protected' : ''}',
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
                        subtitle,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.bgPrimary.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 150,
                        child: ProgressBar(
                          progress: usedProgress,
                          color: AppTheme.bgPrimary,
                          showPercentage: false,
                        ),
                      ),
                    ],
                  ),
                  DaysRemainingBox(daysRemaining: daysRemaining),
                ],
              ),
            ),

            if (weeklyAlert != null) ...[
              const SizedBox(height: 12),
              weeklyAlert,
            ],

            if (recommendations.isNotEmpty) ...[
              const SizedBox(height: 12),
              ...recommendations.take(2).map((recommendation) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _buildRecommendationCard(context, recommendation),
                  )),
            ],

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
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => context.go('/protected-funds'),
                borderRadius: BorderRadius.circular(AppRadius.md),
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
                      const Icon(
                        Icons.lock_outline,
                        size: 18,
                        color: AppTheme.accent2,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Protected Funds',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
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
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _greetingForNow() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  int _calculateDaysRemainingInCurrentWeek(Budget? budget, int currentWeek) {
    if (budget == null || currentWeek <= 0) return 0;

    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);
    final normalizedStart = DateTime(
      budget.startDate.year,
      budget.startDate.month,
      budget.startDate.day,
    );

    final weekStart =
        normalizedStart.add(Duration(days: (currentWeek - 1) * 7));
    final weekEnd = weekStart.add(const Duration(days: 6));

    if (normalizedToday.isAfter(weekEnd)) return 0;
    if (normalizedToday.isBefore(weekStart)) return 7;

    return (weekEnd.difference(normalizedToday).inDays + 1).clamp(0, 7).toInt();
  }

  Widget _buildPeriodStatusCard(
    BuildContext context,
    Budget budget,
    BudgetPeriodStatus periodStatus,
    double emergencyAvailable,
    double spendableRemaining,
    List<BudgetAdjustmentRecommendation> recommendations,
  ) {
    final endDate = _formatDateLabel(budget.endDate);
    final weekLine =
        'Week ${periodStatus.currentWeek} of ${periodStatus.totalWeeks}';
    final carryableSavings = budget.savingsTotal.toDouble();
    final carryableEmergency = emergencyAvailable.clamp(0.0, double.infinity);

    final statusLine = periodStatus.isExpired
        ? 'This budget period ended ${periodStatus.daysUntilEnd.abs()} day(s) ago.'
        : periodStatus.daysUntilEnd == 0
            ? 'This budget period ends today.'
            : 'This budget period ends in ${periodStatus.daysUntilEnd} day(s).';

    final cardColor = periodStatus.isExpired
        ? AppTheme.danger
        : periodStatus.isFinalWeek
            ? AppTheme.warn
            : AppTheme.accent2;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: cardColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$weekLine · Ends $endDate',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: cardColor,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            statusLine,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textPrimary,
                  fontSize: 12,
                ),
          ),
          if (periodStatus.isExpired || periodStatus.isFinalWeek) ...[
            const SizedBox(height: 8),
            Text(
              'Carry-over preview: Savings ${carryableSavings.toStringAsFixed(0)} + Emergency ${carryableEmergency.toStringAsFixed(0)} TZS',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppTheme.textMuted,
                    fontSize: 11,
                  ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => _showPeriodCloseSummarySheet(
                  context,
                  budget: budget,
                  spendableRemaining: spendableRemaining,
                  carryableSavings: carryableSavings,
                  carryableEmergency: carryableEmergency,
                  recommendations: recommendations,
                ),
                icon: const Icon(Icons.summarize_outlined, size: 16),
                label: const Text('Review Period Closeout'),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: cardColor.withValues(alpha: 0.6)),
                  foregroundColor: cardColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showPeriodCloseSummarySheet(
    BuildContext context, {
    required Budget budget,
    required double spendableRemaining,
    required double carryableSavings,
    required double carryableEmergency,
    required List<BudgetAdjustmentRecommendation> recommendations,
  }) {
    final carryoverTotal = (carryableSavings + carryableEmergency)
        .clamp(0, double.infinity)
        .toDouble();

    final recommendation = _buildPeriodCloseRecommendation(
      spendableRemaining: spendableRemaining,
      carryoverTotal: carryoverTotal,
      recommendations: recommendations,
    );

    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Period Close Summary',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppTheme.textPrimary,
                      ),
                ),
                const SizedBox(height: 12),
                _buildCloseoutMetricRow(
                  context,
                  label: 'Spendable remaining',
                  value: '${_formatTzs(spendableRemaining)} TZS',
                  valueColor: spendableRemaining < 0
                      ? AppTheme.danger
                      : AppTheme.textPrimary,
                ),
                _buildCloseoutMetricRow(
                  context,
                  label: 'Carry-over estimate',
                  value: '${_formatTzs(carryoverTotal)} TZS',
                  valueColor: AppTheme.accent,
                ),
                _buildCloseoutMetricRow(
                  context,
                  label: 'Savings balance',
                  value: '${_formatTzs(carryableSavings)} TZS',
                  valueColor: AppTheme.accent,
                ),
                _buildCloseoutMetricRow(
                  context,
                  label: 'Emergency available',
                  value: '${_formatTzs(carryableEmergency)} TZS',
                  valueColor: AppTheme.warn,
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.surface2,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Text(
                    recommendation,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textMuted,
                          fontSize: 11,
                        ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      context.go('/budget-setup/step1-2?carryover=include');
                    },
                    icon: const Icon(Icons.savings_outlined, size: 16),
                    label: const Text('Carry Over Protected Funds'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      context.go('/budget-setup/step1-2?carryover=exclude');
                    },
                    icon: const Icon(Icons.restart_alt, size: 16),
                    label: const Text('Start Fresh Budget'),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Current period: ${_formatDateLabel(budget.startDate)} to ${_formatDateLabel(budget.endDate)}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.textMuted,
                        fontSize: 10,
                      ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCloseoutMetricRow(
    BuildContext context, {
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textMuted,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: valueColor,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }

  String _buildPeriodCloseRecommendation({
    required double spendableRemaining,
    required double carryoverTotal,
    required List<BudgetAdjustmentRecommendation> recommendations,
  }) {
    if (spendableRemaining < 0 && carryoverTotal <= 0) {
      return 'You ended over spendable balance and have no protected carry-over. Start fresh and reduce non-essential categories next period.';
    }

    if (spendableRemaining < 0 && carryoverTotal > 0) {
      return 'You finished over spendable balance, but protected funds are available to carry. Carry over protected funds, then tighten your weekly plan in high-variance categories.';
    }

    if (recommendations.isNotEmpty) {
      return 'Top adjustment signal for your next period: ${recommendations.first.reason}';
    }

    return 'You ended this period in a stable position. Carry over protected balances to preserve buffer and keep your current weekly structure.';
  }

  String _formatTzs(double amount) {
    final sign = amount < 0 ? '-' : '';
    final digits = amount.abs().toStringAsFixed(0);
    final formatted = digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    return '$sign$formatted';
  }

  Widget _buildRecommendationCard(
    BuildContext context,
    BudgetAdjustmentRecommendation recommendation,
  ) {
    final isIncrease = recommendation.delta > 0;
    final recommendationColor = isIncrease ? AppTheme.warn : AppTheme.accent;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: recommendationColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: recommendationColor.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Smart Suggestion: ${recommendation.category.label}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: recommendationColor,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            recommendation.reason,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textPrimary,
                  fontSize: 11,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Weekly target: ${recommendation.currentWeeklyAllocation.toStringAsFixed(0)} -> ${recommendation.recommendedWeeklyAllocation.toStringAsFixed(0)} TZS',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppTheme.textMuted,
                  fontSize: 11,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyTransitionBanner(
    BuildContext context,
    WidgetRef ref,
    String budgetId,
    WeeklyTransitionSummary summary,
  ) {
    final overBy = (summary.spent - summary.weeklyBudget)
        .clamp(0, double.infinity)
        .toDouble();

    final message = summary.weeklyBudget <= 0
        ? 'Week ${summary.completedWeek} is complete. Add protected funds and living costs to unlock weekly summaries.'
        : summary.wasOverBudget
            ? 'Week ${summary.completedWeek} wrap-up: you spent ${summary.spent.toStringAsFixed(0)} TZS and went over by ${overBy.toStringAsFixed(0)} TZS.'
            : 'Week ${summary.completedWeek} wrap-up: you spent ${summary.spent.toStringAsFixed(0)} of ${summary.weeklyBudget.toStringAsFixed(0)} TZS and stayed on track.';

    return AlertBanner(
      type: summary.wasOverBudget ? AlertType.warning : AlertType.info,
      message: message,
      onDismiss: () {
        ref
            .read(weeklySummaryAcknowledgementProvider.notifier)
            .markShown(budgetId: budgetId, currentWeek: summary.currentWeek);
      },
    );
  }

  String _formatDateLabel(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  AlertBanner? _buildWeeklyAlert({
    required double weeklyBudget,
    required double weeklyRemaining,
    required double weeklyUsageRatio,
  }) {
    if (weeklyBudget <= 0) {
      return const AlertBanner(
        type: AlertType.info,
        message:
            'Set up your budget amounts to unlock weekly tracking insights.',
      );
    }

    if (weeklyUsageRatio >= 1) {
      return AlertBanner(
        type: AlertType.danger,
        message:
            'You are over budget by ${(-weeklyRemaining).toStringAsFixed(0)} TZS this week.',
      );
    }

    if (weeklyUsageRatio >= 0.8) {
      return AlertBanner(
        type: AlertType.warning,
        message:
            'You have used ${(weeklyUsageRatio * 100).toStringAsFixed(0)}% of this week\'s budget.',
      );
    }

    return null;
  }
}
