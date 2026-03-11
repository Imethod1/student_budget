import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_budget_manager/models/models.dart';
import 'package:student_budget_manager/providers/providers.dart';
import 'package:student_budget_manager/utils/variance_analyzer.dart';

void main() {
  group('Feasibility providers', () {
    test('adaptiveEpsilonProvider stays 0 when fewer than 15 expenses exist',
        () {
      final budget = _buildBudget(weeklyBudget: 1000);
      final expenses = List<Expense>.generate(
        14,
        (i) => _expense(i.toString(), 100, ExpenseCategory.food),
      );

      final container = ProviderContainer(
        overrides: [
          currentBudgetProvider.overrideWith((ref) => budget),
          allExpensesProvider.overrideWith((ref) => expenses),
        ],
      );
      addTearDown(container.dispose);

      final epsilon = container.read(adaptiveEpsilonProvider);
      expect(epsilon, 0);
    });

    test('adaptiveEpsilonProvider activates and applies 15 percent cap', () {
      final budget = _buildBudget(weeklyBudget: 1000);
      final expenses = List<Expense>.generate(
        15,
        (i) => _expense(i.toString(), 100, ExpenseCategory.food),
      );

      final variances = <ExpenseCategory, CategoryVariance>{
        ExpenseCategory.food: const CategoryVariance(
          category: ExpenseCategory.food,
          plannedWeekly: 100,
          actualWeekly: 200,
          varianceAmount: 100,
          sampledWeeks: 4,
        ),
        ExpenseCategory.transport: const CategoryVariance(
          category: ExpenseCategory.transport,
          plannedWeekly: 100,
          actualWeekly: 250,
          varianceAmount: 150,
          sampledWeeks: 4,
        ),
        ExpenseCategory.academic: const CategoryVariance(
          category: ExpenseCategory.academic,
          plannedWeekly: 100,
          actualWeekly: 150,
          varianceAmount: 50,
          sampledWeeks: 4,
        ),
      };

      final container = ProviderContainer(
        overrides: [
          currentBudgetProvider.overrideWith((ref) => budget),
          allExpensesProvider.overrideWith((ref) => expenses),
          categoryVarianceProvider.overrideWith((ref) => variances),
        ],
      );
      addTearDown(container.dispose);

      final epsilon = container.read(adaptiveEpsilonProvider);
      expect(epsilon, 150);
    });

    test('enhancedFeasibilityCheckProvider uses epsilon tolerance boundary',
        () {
      final withinTolerance = ProviderContainer(
        overrides: [
          budgetDifferenceProvider.overrideWith((ref) => -50),
          adaptiveEpsilonProvider.overrideWith((ref) => 60),
        ],
      );
      addTearDown(withinTolerance.dispose);

      final outsideTolerance = ProviderContainer(
        overrides: [
          budgetDifferenceProvider.overrideWith((ref) => -70),
          adaptiveEpsilonProvider.overrideWith((ref) => 60),
        ],
      );
      addTearDown(outsideTolerance.dispose);

      expect(withinTolerance.read(enhancedFeasibilityCheckProvider), isTrue);
      expect(outsideTolerance.read(enhancedFeasibilityCheckProvider), isFalse);
    });
  });
}

Budget _buildBudget({required double weeklyBudget}) {
  final start = DateTime(2026, 1, 1);
  return Budget(
    id: 'budget-1',
    userId: 'user-1',
    totalMoney: 1000000,
    durationWeeks: 10,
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
    weeklyBudget: weeklyBudget,
    startDate: start,
    endDate: start.add(const Duration(days: 70)),
    createdAt: start,
    isFeasible: true,
    feasibilityStatus: 'feasible',
    categoryAllocations: const {
      'food': 300000,
      'transport': 200000,
      'academic': 150000,
      'personal': 200000,
      'other': 150000,
    },
  );
}

Expense _expense(String id, double amount, ExpenseCategory category) {
  final now = DateTime(2026, 1, 1);
  return Expense(
    id: id,
    budgetId: 'budget-1',
    amount: amount,
    category: category,
    date: now,
    weekNumber: 1,
    note: null,
    createdAt: now,
  );
}
