import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../config/theme.dart';
import '../models/models.dart';
import '../providers/providers.dart';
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
    final categorySummaries = ref.watch(categorySummariesProvider);
    final totalExpenses = ref.watch(totalExpensesProvider);
    final weeklyBudget = ref.watch(calculatedWeeklyBudgetProvider);

    // Calculate category spending for donut chart
    final chartData = _prepareChartData(categorySummaries);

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
                    'Reports',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontFamily: 'Fraunces',
                          fontWeight: FontWeight.w700,
                        ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Period Filter
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        _buildPeriodTab('This Semester', 'semester'),
                        _buildPeriodTab('This Month', 'month'),
                        _buildPeriodTab('This Week', 'week'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Insights Section
                  _buildInsightsSection(
                      context, categorySummaries, totalExpenses),

                  const SizedBox(height: 24),

                  // Donut Chart Section
                  _buildDonutChartSection(context, chartData, totalExpenses),

                  const SizedBox(height: 32),

                  // Weekly Trend Chart
                  _buildWeeklyTrendSection(context, weeklyBudget),

                  const SizedBox(height: 32),

                  // Comparison Metrics
                  _buildComparisonSection(context),

                  const SizedBox(height: 32),

                  // Projection Card
                  _buildProjectionCard(context),

                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        ));
  }

  Widget _buildInsightsSection(
    BuildContext context,
    Map<ExpenseCategory, CategorySummary> summaries,
    double totalExpenses,
  ) {
    // Find top spending category
    ExpenseCategory? topCategory;
    double topAmount = 0;
    for (final entry in summaries.entries) {
      if (entry.value.totalSpent > topAmount) {
        topAmount = entry.value.totalSpent;
        topCategory = entry.key;
      }
    }

    // Calculate insights
    final avgDailySpending = totalExpenses / 7; // Assuming weekly data
    final weeklyBudget = ref.watch(calculatedWeeklyBudgetProvider);
    final weeklySpent = ref.watch(currentWeekExpensesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Insights & Analytics',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 12),

        // Top spending category
        if (topCategory != null && topAmount > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TopSpendingCategory(
              category: topCategory,
              amount: topAmount,
              percentage:
                  totalExpenses > 0 ? (topAmount / totalExpenses * 100) : 0,
            ),
          ),

        // Insights cards
        if (weeklySpent > weeklyBudget * 0.8)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InsightCard(
              emoji: '⚠️',
              title: 'Slow Down!',
              description:
                  'You\'ve used ${(weeklySpent / weeklyBudget * 100).toStringAsFixed(0)}% of your weekly budget.',
              accentColor: AppTheme.warn,
            ),
          ),

        if (avgDailySpending > weeklyBudget / 7 * 1.2)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InsightCard(
              emoji: '🔥',
              title: 'High Daily Spending',
              description:
                  'Your daily average is ${avgDailySpending.toStringAsFixed(0)} TZS. Try to reduce it.',
              accentColor: AppTheme.danger,
            ),
          ),

        if (weeklySpent < weeklyBudget * 0.5)
          const InsightCard(
            emoji: '✨',
            title: 'Great Job!',
            description: 'You\'re on track and spending wisely. Keep it up!',
            accentColor: AppTheme.accent,
          ),
      ],
    );
  }

  Widget _buildComparisonSection(BuildContext context) {
    // Mock data for comparison (in production, fetch from API)
    final thisWeek = ref.watch(currentWeekExpensesProvider);
    final lastWeek = thisWeek * 0.85; // Mock last week data
    final thisMonth = thisWeek * 4.2;
    final lastMonth = thisMonth * 1.1;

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

  Widget _buildPeriodTab(String label, String value) {
    final isSelected = _selectedPeriod == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedPeriod = value);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppTheme.bgPrimary : AppTheme.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDonutChartSection(
    BuildContext context,
    List<_ChartDataPoint> chartData,
    double totalExpenses,
  ) {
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
          child: Column(
            children: [
              // Donut Chart
              SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sections: chartData.asMap().entries.map((entry) {
                      final data = entry.value;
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
              // Legend
              Column(
                children: chartData.map((data) {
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

  Widget _buildWeeklyTrendSection(BuildContext context, double weeklyBudget) {
    // Weekly trend horizontal bars
    final weeklyData = [
      _WeeklyDataPoint('Week 1', 45000, SpendingStatus.safe),
      _WeeklyDataPoint('Week 2', 38000, SpendingStatus.safe),
      _WeeklyDataPoint('Week 3', 52000, SpendingStatus.caution),
    ];
    final maxAmount =
        weeklyData.map((d) => d.amount).reduce((a, b) => a > b ? a : b);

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
          child: Column(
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
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
                      '${(data.amount / 1000).toStringAsFixed(0)}k',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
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

  Widget _buildProjectionCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.accent, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📊 Projection',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'At your current spending rate, you\'ll finish your budget in week 6.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle, size: 16, color: AppTheme.accent),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'On track with 1-week buffer',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.accent,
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

  List<_ChartDataPoint> _prepareChartData(
      Map<ExpenseCategory, CategorySummary> summaries) {
    return [
      _ChartDataPoint(
        label: ExpenseCategory.food.label,
        amount: summaries[ExpenseCategory.food]?.totalSpent ?? 0,
        color: _getCategoryColor(ExpenseCategory.food),
      ),
      _ChartDataPoint(
        label: ExpenseCategory.transport.label,
        amount: summaries[ExpenseCategory.transport]?.totalSpent ?? 0,
        color: _getCategoryColor(ExpenseCategory.transport),
      ),
      _ChartDataPoint(
        label: ExpenseCategory.academic.label,
        amount: summaries[ExpenseCategory.academic]?.totalSpent ?? 0,
        color: _getCategoryColor(ExpenseCategory.academic),
      ),
      _ChartDataPoint(
        label: ExpenseCategory.personal.label,
        amount: summaries[ExpenseCategory.personal]?.totalSpent ?? 0,
        color: _getCategoryColor(ExpenseCategory.personal),
      ),
    ];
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

  _ChartDataPoint({
    required this.label,
    required this.amount,
    required this.color,
  });
}

class _WeeklyDataPoint {
  final String label;
  final double amount;
  final SpendingStatus status;

  _WeeklyDataPoint(this.label, this.amount, this.status);
}

extension on SpendingStatus {}
