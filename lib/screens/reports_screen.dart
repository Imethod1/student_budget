p





import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';
import '../utils/variance_analyzer.dart';
import '../widgets/insights_widgets.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String _selectedPeriod = 'semester'; // semester, month, week

  @override
  Widget build(BuildContext context) {
    final budget = ref.watch(currentBudgetProvider);
    final allExpenses = ref.watch(allExpensesProvider);
    final weeklyBudget = ref.watch(calculatedWeeklyBudgetProvider);
    final totalExpensesAllTime = ref.watch(totalExpensesProvider);
    final currentWeek = ref.watch(currentWeekNumberProvider);
    final variances = ref.watch(categoryVarianceProvider);
    final recommendations = ref.watch(budgetAdjustmentRecommendationsProvider);

    final periodExpenses = _filterExpensesForPeriod(
      expenses: allExpenses,
      period: _selectedPeriod,
      budget: budget,
    );
    final totalExpenses =
        periodExpenses.fold<double>(0, (sum, expense) => sum + expense.amount);
    final chartData = _prepareChartData(periodExpenses);
    final weeklyTrendData = _buildWeeklyTrendData(
      expenses: allExpenses,
      budget: budget,
      currentWeek: currentWeek,
      weeklyBudget: weeklyBudget,
    );

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reports',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment<String>(
                      value: 'semester',
                      label: Text('Budget Period'),
                      icon: Icon(Icons.calendar_month_outlined, size: 16),
                    ),
                    ButtonSegment<String>(
                      value: 'month',
                      label: Text('Month'),
                      icon: Icon(Icons.date_range_outlined, size: 16),
                    ),
                    ButtonSegment<String>(
                      value: 'week',
                      label: Text('Week'),
                      icon: Icon(Icons.view_week_outlined, size: 16),
                    ),
                  ],
                  selected: {_selectedPeriod},
                  onSelectionChanged: (selection) {
                    setState(() => _selectedPeriod = selection.first);
                  },
                ),
                const SizedBox(height: 24),
                _buildInsightsSection(
                  context,
                  periodExpenses: periodExpenses,
                  totalExpenses: totalExpenses,
                  weeklyBudget: weeklyBudget,
                ),
                const SizedBox(height: 24),
                _buildDonutChartSection(context, chartData, totalExpenses),
                const SizedBox(height: 32),
                _buildWeeklyTrendSection(
                  context,
                  weeklyData: weeklyTrendData,
                  weeklyBudget: weeklyBudget,
                ),
                const SizedBox(height: 32),
                _buildVarianceSection(
                  context,
                  variances: variances,
                  recommendations: recommendations,
                ),
                const SizedBox(height: 32),
                _buildComparisonSection(context, allExpenses),
                const SizedBox(height: 32),
                _buildProjectionCard(
                  context,
                  budget: budget,
                  totalExpensesAllTime: totalExpensesAllTime,
                  currentWeek: currentWeek,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInsightsSection(
    BuildContext context, {
    required List<Expense> periodExpenses,
    required double totalExpenses,
    required double weeklyBudget,
  }) {
    if (periodExpenses.isEmpty) {
      return const InsightCard(
        icon: Icons.insights_outlined,
        title: 'No Data Yet',
        description: 'Add expenses to unlock trends and insights.',
        accentColor: AppTheme.accent2,
      );
    }

    final spentByCategory = <ExpenseCategory, double>{
      ExpenseCategory.food: 0,
      ExpenseCategory.transport: 0,
      ExpenseCategory.academic: 0,
      ExpenseCategory.personal: 0,
    };

    for (final expense in periodExpenses) {
      if (spentByCategory.containsKey(expense.category)) {
        spentByCategory[expense.category] =
            spentByCategory[expense.category]! + expense.amount;
      }
    }

    final topEntry = spentByCategory.entries
        .reduce((best, current) => current.value > best.value ? current : best);

    final avgExpense = totalExpenses / periodExpenses.length;
    final weeklySpent = ref.watch(currentWeekExpensesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Insights & Analytics',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 12),
        if (topEntry.value > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TopSpendingCategory(
              category: topEntry.key,
              amount: topEntry.value,
              percentage: totalExpenses > 0
                  ? (topEntry.value / totalExpenses * 100)
                  : 0,
            ),
          ),
        if (weeklyBudget > 0 && weeklySpent >= weeklyBudget)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InsightCard(
              icon: Icons.error_outline,
              title: 'Weekly Budget Exceeded',
              description:
                  'This week is over budget by ${(weeklySpent - weeklyBudget).toStringAsFixed(0)} TZS.',
              accentColor: AppTheme.danger,
            ),
          ),
        if (weeklyBudget > 0 &&
            weeklySpent >= weeklyBudget * 0.8 &&
            weeklySpent < weeklyBudget)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InsightCard(
              icon: Icons.warning_amber_rounded,
              title: 'Approaching Weekly Limit',
              description:
                  'You have used ${(weeklySpent / weeklyBudget * 100).toStringAsFixed(0)}% of this week\'s budget.',
              accentColor: AppTheme.warn,
            ),
          ),
        InsightCard(
          icon: Icons.analytics_outlined,
          title: 'Average Expense Size',
          description:
              'Your average transaction this period is ${avgExpense.toStringAsFixed(0)} TZS.',
          accentColor: AppTheme.accent,
        ),
      ],
    );
  }

  Widget _buildComparisonSection(BuildContext context, List<Expense> expenses) {
    final now = DateTime.now();
    final thisWeekStart = _startOfWeek(now);
    final nextWeekStart = thisWeekStart.add(const Duration(days: 7));
    final lastWeekStart = thisWeekStart.subtract(const Duration(days: 7));

    final thisWeek = _sumInRange(expenses, thisWeekStart, nextWeekStart);
    final lastWeek = _sumInRange(expenses, lastWeekStart, thisWeekStart);

    final thisMonthStart = DateTime(now.year, now.month, 1);
    final nextMonthStart = DateTime(now.year, now.month + 1, 1);
    final lastMonthStart = DateTime(now.year, now.month - 1, 1);

    final thisMonth = _sumInRange(expenses, thisMonthStart, nextMonthStart);
    final lastMonth = _sumInRange(expenses, lastMonthStart, thisMonthStart);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Spending Comparison',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ComparisonMetric(
                label: 'This Week',
                currentValue: thisWeek,
                previousValue: lastWeek,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ComparisonMetric(
                label: 'This Month',
                currentValue: thisMonth,
                previousValue: lastMonth,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDonutChartSection(
    BuildContext context,
    List<_ChartDataPoint> chartData,
    double totalExpenses,
  ) {
    final nonZeroData = chartData.where((data) => data.amount > 0).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Spending by Category',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: nonZeroData.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No category spend for this period yet.',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppTheme.textMuted),
                    ),
                  ),
                )
              : Column(
                  children: [
                    SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sections: nonZeroData.map((data) {
                            final percentage = totalExpenses > 0
                                ? (data.amount / totalExpenses * 100)
                                : 0;

                            return PieChartSectionData(
                              color: data.color,
                              value: data.amount,
                              title: '${percentage.toStringAsFixed(0)}%',
                              radius: 60,
                              titleStyle: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            );
                          }).toList(),
                          centerSpaceRadius: 40,
                          sectionsSpace: 2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Column(
                      children: nonZeroData.map((data) {
                        final percentage = totalExpenses > 0
                            ? (data.amount / totalExpenses * 100)
                            : 0;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: data.color,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  data.label,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                              Text(
                                '${percentage.toStringAsFixed(0)}%',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${data.amount.toStringAsFixed(0)} TZS',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildWeeklyTrendSection(
    BuildContext context, {
    required List<_WeeklyDataPoint> weeklyData,
    required double weeklyBudget,
  }) {
    final maxAmount = weeklyData.isEmpty
        ? 1.0
        : weeklyData
            .map((data) => data.amount)
            .fold<double>(0, (max, value) => value > max ? value : max)
            .clamp(1.0, double.infinity);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Weekly Trend',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: weeklyData.isEmpty
              ? Text(
                  'No weekly history yet.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppTheme.textMuted),
                )
              : Column(
                  children: weeklyData.map((data) {
                    final barColor = data.status == SpendingStatus.safe
                        ? AppTheme.accent
                        : data.status == SpendingStatus.caution
                            ? AppTheme.warn
                            : AppTheme.danger;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 52,
                            child: Text(
                              data.label,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppTheme.textMuted,
                                    fontSize: 11,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: data.amount / maxAmount,
                                backgroundColor: AppTheme.border,
                                color: barColor,
                                minHeight: 8,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            weeklyBudget > 0
                                ? '${(data.amount / 1000).toStringAsFixed(0)}k'
                                : '0k',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: barColor,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 11,
                                    ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildProjectionCard(
    BuildContext context, {
    required Budget? budget,
    required double totalExpensesAllTime,
    required int currentWeek,
  }) {
    if (budget == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border),
        ),
        child: Text(
          'Create a budget to view spending projections.',
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: AppTheme.textMuted),
        ),
      );
    }

    final safeCurrentWeek =
        currentWeek.clamp(1, math.max(1, budget.durationWeeks)).toInt();
    final weeksRemaining = math.max(0, budget.durationWeeks - safeCurrentWeek);
    final avgWeeklySpend = totalExpensesAllTime / safeCurrentWeek;
    final projectedEndSpend =
        totalExpensesAllTime + (avgWeeklySpend * weeksRemaining);
    final projectedBalance = budget.spendableMoney - projectedEndSpend;
    final onTrack = projectedBalance >= 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: onTrack ? AppTheme.accent : AppTheme.warn,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Projection',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 8),
          Text(
            onTrack
                ? 'At this pace, you can finish with ${projectedBalance.toStringAsFixed(0)} TZS left.'
                : 'At this pace, you may run short by ${(-projectedBalance).toStringAsFixed(0)} TZS.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (onTrack ? AppTheme.accent : AppTheme.warn)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Icon(
                  onTrack ? Icons.check_circle : Icons.warning_amber_rounded,
                  size: 16,
                  color: onTrack ? AppTheme.accent : AppTheme.warn,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$weeksRemaining week(s) remaining in this budget cycle',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: onTrack ? AppTheme.accent : AppTheme.warn,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVarianceSection(
    BuildContext context, {
    required Map<ExpenseCategory, CategoryVariance> variances,
    required List<BudgetAdjustmentRecommendation> recommendations,
  }) {
    final visibleVariances = variances.entries
        .where((entry) => entry.key != ExpenseCategory.other)
        .where((entry) =>
            entry.value.plannedWeekly > 0 || entry.value.actualWeekly > 0)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Adjustment Signals',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: visibleVariances.isEmpty
              ? Text(
                  'Track a little more spending to unlock category adjustment signals.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppTheme.textMuted),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (recommendations.isEmpty)
                      Text(
                        'Your recent spending is broadly aligned with plan.',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppTheme.textMuted),
                      )
                    else
                      ...recommendations.take(3).map(
                            (recommendation) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    recommendation.delta > 0
                                        ? Icons.trending_up
                                        : Icons.trending_down,
                                    size: 16,
                                    color: recommendation.delta > 0
                                        ? AppTheme.warn
                                        : AppTheme.accent,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          recommendation.category.label,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                color: AppTheme.textPrimary,
                                              ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          recommendation.reason,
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
                                ],
                              ),
                            ),
                          ),
                    const Divider(height: 24, color: AppTheme.border),
                    ...visibleVariances.take(4).map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildVarianceRow(context, entry),
                          ),
                        ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildVarianceRow(
    BuildContext context,
    MapEntry<ExpenseCategory, CategoryVariance> entry,
  ) {
    final variance = entry.value;
    final isOverPlan = variance.varianceAmount > 0;
    final accent = isOverPlan ? AppTheme.warn : AppTheme.accent;
    final varianceText =
        '${isOverPlan ? '+' : ''}${variance.variancePercent.toStringAsFixed(0)}%';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.key.label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.textPrimary,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                'Planned ${variance.plannedWeekly.toStringAsFixed(0)} · Actual ${variance.actualWeekly.toStringAsFixed(0)} TZS/week',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textMuted,
                      fontSize: 11,
                    ),
              ),
            ],
          ),
        ),
        Text(
          varianceText,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }

  List<Expense> _filterExpensesForPeriod({
    required List<Expense> expenses,
    required String period,
    required Budget? budget,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (period) {
      case 'week':
        final weekStart = _startOfWeek(today);
        final weekEnd = weekStart.add(const Duration(days: 7));
        return expenses.where((expense) {
          final date = DateTime(
            expense.date.year,
            expense.date.month,
            expense.date.day,
          );
          return !date.isBefore(weekStart) && date.isBefore(weekEnd);
        }).toList();
      case 'month':
        return expenses
            .where(
              (expense) =>
                  expense.date.year == now.year &&
                  expense.date.month == now.month,
            )
            .toList();
      case 'semester':
      default:
        if (budget == null) return expenses;
        final start = DateTime(
          budget.startDate.year,
          budget.startDate.month,
          budget.startDate.day,
        );
        final endExclusive = DateTime(
          budget.endDate.year,
          budget.endDate.month,
          budget.endDate.day,
        ).add(const Duration(days: 1));

        return expenses.where((expense) {
          final date = DateTime(
            expense.date.year,
            expense.date.month,
            expense.date.day,
          );
          return !date.isBefore(start) && date.isBefore(endExclusive);
        }).toList();
    }
  }

  List<_ChartDataPoint> _prepareChartData(List<Expense> expenses) {
    final totals = <ExpenseCategory, double>{
      ExpenseCategory.food: 0,
      ExpenseCategory.transport: 0,
      ExpenseCategory.academic: 0,
      ExpenseCategory.personal: 0,
    };

    for (final expense in expenses) {
      if (totals.containsKey(expense.category)) {
        totals[expense.category] = totals[expense.category]! + expense.amount;
      }
    }

    return totals.entries
        .map(
          (entry) => _ChartDataPoint(
            label: entry.key.label,
            amount: entry.value,
            color: _getCategoryColor(entry.key),
          ),
        )
        .toList();
  }

  List<_WeeklyDataPoint> _buildWeeklyTrendData({
    required List<Expense> expenses,
    required Budget? budget,
    required int currentWeek,
    required double weeklyBudget,
  }) {
    if (budget == null) return const [];

    final startWeek = math.max(1, currentWeek - 3);
    final trend = <_WeeklyDataPoint>[];

    for (int week = startWeek; week <= currentWeek; week++) {
      final amount = expenses.where((expense) {
        final expenseWeek = expense.weekNumber ??
            _weekNumberForDate(
              expenseDate: expense.date,
              budgetStartDate: budget.startDate,
              durationWeeks: budget.durationWeeks,
            );
        return expenseWeek == week;
      }).fold<double>(0, (sum, expense) => sum + expense.amount);

      trend.add(
        _WeeklyDataPoint(
          label: 'W$week',
          amount: amount,
          status: _statusForWeek(amount, weeklyBudget),
        ),
      );
    }

    return trend;
  }

  SpendingStatus _statusForWeek(double spent, double weeklyBudget) {
    if (weeklyBudget <= 0) return SpendingStatus.safe;
    if (spent >= weeklyBudget) return SpendingStatus.danger;
    if (spent >= weeklyBudget * 0.8) return SpendingStatus.caution;
    return SpendingStatus.safe;
  }

  int _weekNumberForDate({
    required DateTime expenseDate,
    required DateTime budgetStartDate,
    required int durationWeeks,
  }) {
    final normalizedExpense =
        DateTime(expenseDate.year, expenseDate.month, expenseDate.day);
    final normalizedStart = DateTime(
      budgetStartDate.year,
      budgetStartDate.month,
      budgetStartDate.day,
    );

    final diffDays = normalizedExpense.difference(normalizedStart).inDays;
    final week = diffDays < 0 ? 1 : (diffDays ~/ 7) + 1;

    if (durationWeeks <= 0) return week <= 0 ? 1 : week;
    return week.clamp(1, durationWeeks).toInt();
  }

  DateTime _startOfWeek(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return normalized.subtract(Duration(days: normalized.weekday - 1));
  }

  double _sumInRange(
      List<Expense> expenses, DateTime start, DateTime endExclusive) {
    return expenses.where((expense) {
      final date = DateTime(
        expense.date.year,
        expense.date.month,
        expense.date.day,
      );
      return !date.isBefore(start) && date.isBefore(endExclusive);
    }).fold<double>(0, (sum, expense) => sum + expense.amount);
  }

  Color _getCategoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return const Color(0xFFBEEF45);
      case ExpenseCategory.transport:
        return const Color(0xFF60A5FA);
      case ExpenseCategory.academic:
        return const Color(0xFFA78BFA);
      case ExpenseCategory.personal:
        return const Color(0xFFEC4899);
      default:
        return AppTheme.textMuted;
    }
  }
}

class _ChartDataPoint {
  final String label;
  final double amount;
  final Color color;

  const _ChartDataPoint({
    required this.label,
    required this.amount,
    required this.color,
  });
}

class _WeeklyDataPoint {
  final String label;
  final double amount;
  final SpendingStatus status;

  const _WeeklyDataPoint({
    required this.label,
    required this.amount,
    required this.status,
  });
}
