import 'package:flutter_test/flutter_test.dart';
import 'package:student_budget_manager/models/models.dart';
import 'package:student_budget_manager/utils/variance_analyzer.dart';

void main() {
  group('VarianceAnalyzer', () {
    test('analyzeVariance computes planned vs actual within history window',
        () {
      final budget = _buildBudget(
        startDate: DateTime(2026, 1, 1),
        durationWeeks: 10,
        categoryAllocations: const {
          'food': 400000,
          'transport': 200000,
          'academic': 100000,
          'personal': 100000,
          'other': 200000,
        },
      );

      final expenses = <Expense>[
        _expense('1', 50000, ExpenseCategory.food, weekNumber: 2),
        _expense('2', 30000, ExpenseCategory.food, weekNumber: 3),
        _expense('3', 50000, ExpenseCategory.food, weekNumber: 5),
        _expense('4', 9000, ExpenseCategory.transport, weekNumber: 1),
        _expense('5', 10000, ExpenseCategory.transport, weekNumber: 5),
      ];

      final variances = VarianceAnalyzer.analyzeVariance(
        expenses: expenses,
        budget: budget,
        currentWeek: 5,
        weeksOfHistory: 4,
      );

      final food = variances[ExpenseCategory.food]!;
      final transport = variances[ExpenseCategory.transport]!;

      expect(food.sampledWeeks, 4);
      expect(food.plannedWeekly, 40000);
      expect(food.actualWeekly, 32500);
      expect(food.varianceAmount, -7500);

      expect(transport.plannedWeekly, 20000);
      expect(transport.actualWeekly, 2500);
      expect(transport.varianceAmount, -17500);

      expect(variances.length, ExpenseCategory.values.length);
    });

    test(
        'analyzeVariance derives week from date and clamps pre-start to week 1',
        () {
      final startDate = DateTime(2026, 1, 10);
      final budget = _buildBudget(
        startDate: startDate,
        durationWeeks: 10,
        categoryAllocations: const {
          'food': 70000,
          'transport': 0,
          'academic': 0,
          'personal': 0,
          'other': 0,
        },
      );

      final expenses = <Expense>[
        _expense(
          '1',
          14000,
          ExpenseCategory.food,
          date: startDate.subtract(const Duration(days: 3)),
          weekNumber: null,
        ),
      ];

      final variances = VarianceAnalyzer.analyzeVariance(
        expenses: expenses,
        budget: budget,
        currentWeek: 2,
        weeksOfHistory: 4,
      );

      final food = variances[ExpenseCategory.food]!;
      expect(food.sampledWeeks, 2);
      expect(food.plannedWeekly, 7000);
      expect(food.actualWeekly, 7000);
      expect(food.varianceAmount, 0);
    });

    test('detectPatterns classifies over, under, and on-track behavior', () {
      final variances = <ExpenseCategory, CategoryVariance>{
        ExpenseCategory.food: const CategoryVariance(
          category: ExpenseCategory.food,
          plannedWeekly: 100,
          actualWeekly: 125,
          varianceAmount: 25,
          sampledWeeks: 4,
        ),
        ExpenseCategory.transport: const CategoryVariance(
          category: ExpenseCategory.transport,
          plannedWeekly: 100,
          actualWeekly: 80,
          varianceAmount: -20,
          sampledWeeks: 4,
        ),
        ExpenseCategory.academic: const CategoryVariance(
          category: ExpenseCategory.academic,
          plannedWeekly: 100,
          actualWeekly: 108,
          varianceAmount: 8,
          sampledWeeks: 4,
        ),
      };

      final patterns = VarianceAnalyzer.detectPatterns(variances);

      expect(
        patterns[ExpenseCategory.food]!.direction,
        EstimationDirection.underEstimated,
      );
      expect(patterns[ExpenseCategory.food]!.isConsistent, isTrue);

      expect(
        patterns[ExpenseCategory.transport]!.direction,
        EstimationDirection.overEstimated,
      );
      expect(patterns[ExpenseCategory.transport]!.isConsistent, isTrue);

      expect(
        patterns[ExpenseCategory.academic]!.direction,
        EstimationDirection.onTrack,
      );
      expect(patterns[ExpenseCategory.academic]!.isConsistent, isFalse);
    });

    test('calculateAdaptiveEpsilon uses required categories and applies cap',
        () {
      final variances = <ExpenseCategory, CategoryVariance>{
        ExpenseCategory.food: const CategoryVariance(
          category: ExpenseCategory.food,
          plannedWeekly: 100,
          actualWeekly: 130,
          varianceAmount: 30,
          sampledWeeks: 4,
        ),
        ExpenseCategory.transport: const CategoryVariance(
          category: ExpenseCategory.transport,
          plannedWeekly: 100,
          actualWeekly: 80,
          varianceAmount: -20,
          sampledWeeks: 4,
        ),
        ExpenseCategory.academic: const CategoryVariance(
          category: ExpenseCategory.academic,
          plannedWeekly: 100,
          actualWeekly: 110,
          varianceAmount: 10,
          sampledWeeks: 4,
        ),
        ExpenseCategory.personal: const CategoryVariance(
          category: ExpenseCategory.personal,
          plannedWeekly: 100,
          actualWeekly: 220,
          varianceAmount: 120,
          sampledWeeks: 4,
        ),
      };

      final uncapped = VarianceAnalyzer.calculateAdaptiveEpsilon(
        variances: variances,
      );
      final capped = VarianceAnalyzer.calculateAdaptiveEpsilon(
        variances: variances,
        weeklyBudgetCap: 200,
      );

      expect(uncapped, 60);
      expect(capped, 30);
    });

    test('generateRecommendations returns consistent meaningful changes sorted',
        () {
      final variances = <ExpenseCategory, CategoryVariance>{
        ExpenseCategory.food: const CategoryVariance(
          category: ExpenseCategory.food,
          plannedWeekly: 100,
          actualWeekly: 130,
          varianceAmount: 30,
          sampledWeeks: 4,
        ),
        ExpenseCategory.transport: const CategoryVariance(
          category: ExpenseCategory.transport,
          plannedWeekly: 100,
          actualWeekly: 95,
          varianceAmount: -5,
          sampledWeeks: 4,
        ),
        ExpenseCategory.academic: const CategoryVariance(
          category: ExpenseCategory.academic,
          plannedWeekly: 100,
          actualWeekly: 100.5,
          varianceAmount: 0.5,
          sampledWeeks: 4,
        ),
      };

      final patterns = <ExpenseCategory, EstimationPattern>{
        ExpenseCategory.food: const EstimationPattern(
          direction: EstimationDirection.underEstimated,
          isConsistent: true,
          averageVarianceAmount: 30,
          averageVariancePercent: 30,
          sampleWeeks: 4,
        ),
        ExpenseCategory.transport: const EstimationPattern(
          direction: EstimationDirection.overEstimated,
          isConsistent: true,
          averageVarianceAmount: -5,
          averageVariancePercent: -5,
          sampleWeeks: 4,
        ),
        ExpenseCategory.academic: const EstimationPattern(
          direction: EstimationDirection.onTrack,
          isConsistent: false,
          averageVarianceAmount: 0.5,
          averageVariancePercent: 0.5,
          sampleWeeks: 4,
        ),
      };

      final recommendations = VarianceAnalyzer.generateRecommendations(
        variances: variances,
        patterns: patterns,
      );

      expect(recommendations.length, 2);
      expect(recommendations.first.category, ExpenseCategory.food);
      expect(recommendations.first.delta, 30);
      expect(recommendations[1].category, ExpenseCategory.transport);
      expect(recommendations[1].delta, -5);
      expect(recommendations.first.reason.contains('consistently'), isTrue);
    });
  });
}

Budget _buildBudget({
  required DateTime startDate,
  required int durationWeeks,
  required Map<String, double> categoryAllocations,
}) {
  return Budget(
    id: 'budget-1',
    userId: 'user-1',
    totalMoney: 1000000,
    durationWeeks: durationWeeks,
    savingsRate: 0.05,
    emergencyRate: 0.10,
    savingsFloor: 50000,
    emergencyFloor: 100000,
    futureIncomeAmount: null,
    futureIncomeWeek: null,
    futureIncomeCertainty: null,
    savingsTotal: 50000,
    emergencyTotal: 100000,
    spendableMoney: 850000,
    weeklyBudget: 85000,
    startDate: startDate,
    endDate: startDate.add(Duration(days: durationWeeks * 7)),
    createdAt: startDate,
    isFeasible: true,
    feasibilityStatus: 'feasible',
    categoryAllocations: categoryAllocations,
  );
}

Expense _expense(
  String id,
  double amount,
  ExpenseCategory category, {
  DateTime? date,
  int? weekNumber,
}) {
  final fallbackDate = DateTime(2026, 1, 1);
  return Expense(
    id: id,
    budgetId: 'budget-1',
    amount: amount,
    category: category,
    date: date ?? fallbackDate,
    weekNumber: weekNumber,
    note: null,
    createdAt: fallbackDate,
  );
}
