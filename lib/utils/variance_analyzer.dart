import '../models/models.dart';

/// Direction of estimation against planned weekly spending.
enum EstimationDirection { onTrack, overEstimated, underEstimated }

/// Weekly variance for one spending category.
class CategoryVariance {
  final ExpenseCategory category;
  final double plannedWeekly;
  final double actualWeekly;
  final double varianceAmount; // actual - planned
  final int sampledWeeks;

  const CategoryVariance({
    required this.category,
    required this.plannedWeekly,
    required this.actualWeekly,
    required this.varianceAmount,
    required this.sampledWeeks,
  });

  double get variancePercent {
    if (plannedWeekly <= 0) return 0;
    return (varianceAmount / plannedWeekly) * 100;
  }
}

/// Pattern summary for a category across recent weeks.
class EstimationPattern {
  final EstimationDirection direction;
  final bool isConsistent;
  final double averageVarianceAmount;
  final double averageVariancePercent;
  final int sampleWeeks;

  const EstimationPattern({
    required this.direction,
    required this.isConsistent,
    required this.averageVarianceAmount,
    required this.averageVariancePercent,
    required this.sampleWeeks,
  });
}

/// Suggested weekly allocation change based on spending history.
class BudgetAdjustmentRecommendation {
  final ExpenseCategory category;
  final double currentWeeklyAllocation;
  final double recommendedWeeklyAllocation;
  final double delta;
  final String reason;

  const BudgetAdjustmentRecommendation({
    required this.category,
    required this.currentWeeklyAllocation,
    required this.recommendedWeeklyAllocation,
    required this.delta,
    required this.reason,
  });
}

/// Utility for learning planned-vs-actual behavior from tracked expenses.
class VarianceAnalyzer {
  static const double significantVariancePercent = 10.0;

  /// Compare recent actual spending to planned weekly allocation.
  static Map<ExpenseCategory, CategoryVariance> analyzeVariance({
    required List<Expense> expenses,
    required Budget budget,
    required int currentWeek,
    int weeksOfHistory = 4,
  }) {
    if (budget.durationWeeks <= 0) return {};

    final boundedCurrentWeek = _clampWeek(currentWeek, budget.durationWeeks);
    final startWeek = boundedCurrentWeek - weeksOfHistory + 1 < 1
        ? 1
        : boundedCurrentWeek - weeksOfHistory + 1;
    final sampledWeeks = boundedCurrentWeek - startWeek + 1;

    final result = <ExpenseCategory, CategoryVariance>{};

    for (final category in ExpenseCategory.values) {
      final plannedTotal = budget.categoryAllocations[category.name] ?? 0;
      final plannedWeekly = (plannedTotal / budget.durationWeeks).toDouble();

      final totalInWindow = expenses.where((expense) {
        if (expense.category != category) return false;
        final week = expense.weekNumber ??
            _weekFromDate(
              expense.date,
              budget.startDate,
              budget.durationWeeks,
            );
        return week >= startWeek && week <= boundedCurrentWeek;
      }).fold<double>(0, (sum, expense) => sum + expense.amount);

      final actualWeekly =
          (sampledWeeks > 0 ? totalInWindow / sampledWeeks : 0).toDouble();
      final varianceAmount = actualWeekly - plannedWeekly;

      result[category] = CategoryVariance(
        category: category,
        plannedWeekly: plannedWeekly,
        actualWeekly: actualWeekly,
        varianceAmount: varianceAmount,
        sampledWeeks: sampledWeeks,
      );
    }

    return result;
  }

  /// Determine if each category is stably over or under planned amounts.
  static Map<ExpenseCategory, EstimationPattern> detectPatterns(
    Map<ExpenseCategory, CategoryVariance> variances,
  ) {
    final patterns = <ExpenseCategory, EstimationPattern>{};

    for (final entry in variances.entries) {
      final variance = entry.value;
      final variancePercent = variance.variancePercent;

      EstimationDirection direction = EstimationDirection.onTrack;
      if (variancePercent > significantVariancePercent) {
        direction = EstimationDirection.underEstimated;
      } else if (variancePercent < -significantVariancePercent) {
        direction = EstimationDirection.overEstimated;
      }

      patterns[entry.key] = EstimationPattern(
        direction: direction,
        isConsistent: direction != EstimationDirection.onTrack,
        averageVarianceAmount: variance.varianceAmount,
        averageVariancePercent: variancePercent,
        sampleWeeks: variance.sampledWeeks,
      );
    }

    return patterns;
  }

  /// Build a practical tolerance from tracked behavior in required categories.
  static double calculateAdaptiveEpsilon({
    required Map<ExpenseCategory, CategoryVariance> variances,
    double? weeklyBudgetCap,
  }) {
    final requiredCategories = <ExpenseCategory>{
      ExpenseCategory.food,
      ExpenseCategory.transport,
      ExpenseCategory.academic,
    };

    final raw = variances.entries
        .where((entry) => requiredCategories.contains(entry.key))
        .fold<double>(0, (sum, entry) {
      return sum + entry.value.varianceAmount.abs();
    });

    if (raw <= 0) return 0;

    final cap = weeklyBudgetCap != null && weeklyBudgetCap > 0
        ? weeklyBudgetCap * 0.15
        : 2000.0;

    return raw.clamp(0, cap);
  }

  /// Recommend weekly allocation updates for categories with meaningful drift.
  static List<BudgetAdjustmentRecommendation> generateRecommendations({
    required Map<ExpenseCategory, CategoryVariance> variances,
    required Map<ExpenseCategory, EstimationPattern> patterns,
  }) {
    final recommendations = <BudgetAdjustmentRecommendation>[];

    for (final category in ExpenseCategory.values) {
      final variance = variances[category];
      final pattern = patterns[category];
      if (variance == null || pattern == null) continue;

      if (!pattern.isConsistent) continue;

      final recommendedWeekly = variance.actualWeekly;
      final delta = recommendedWeekly - variance.plannedWeekly;

      if (delta.abs() < 1) continue;

      final directionText = delta > 0 ? 'increase' : 'reduce';
      final reason =
          '${category.label} is consistently ${(pattern.averageVariancePercent).abs().toStringAsFixed(0)}% ${delta > 0 ? 'above' : 'below'} plan; $directionText weekly allocation.';

      recommendations.add(
        BudgetAdjustmentRecommendation(
          category: category,
          currentWeeklyAllocation: variance.plannedWeekly,
          recommendedWeeklyAllocation: recommendedWeekly,
          delta: delta,
          reason: reason,
        ),
      );
    }

    recommendations.sort((a, b) => b.delta.abs().compareTo(a.delta.abs()));

    return recommendations;
  }

  static int _weekFromDate(
    DateTime date,
    DateTime budgetStartDate,
    int durationWeeks,
  ) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final normalizedStart = DateTime(
      budgetStartDate.year,
      budgetStartDate.month,
      budgetStartDate.day,
    );

    final diffDays = normalizedDate.difference(normalizedStart).inDays;
    final week = diffDays < 0 ? 1 : (diffDays ~/ 7) + 1;
    return _clampWeek(week, durationWeeks);
  }

  static int _clampWeek(int week, int durationWeeks) {
    if (durationWeeks <= 0) return week <= 0 ? 1 : week;
    return week.clamp(1, durationWeeks);
  }
}
