import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_budget_manager/models/models.dart';
import 'package:student_budget_manager/providers/providers.dart';

void main() {
  group('Week number expense grouping', () {
    test('groups date-based expenses into the current week', () {
      final budget = _buildBudget(
        startDate: DateTime(2026, 1, 1),
        durationWeeks: 10,
      );

      final expenses = <Expense>[
        _expense(
          id: 'w1',
          amount: 5000,
          date: DateTime(2026, 1, 2),
          weekNumber: null,
        ),
        _expense(
          id: 'w2',
          amount: 12000,
          date: DateTime(2026, 1, 10),
          weekNumber: null,
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          currentBudgetProvider.overrideWith((ref) => budget),
          allExpensesProvider.overrideWith((ref) => expenses),
          currentWeekNumberProvider.overrideWith((ref) => 2),
        ],
      );
      addTearDown(container.dispose);

      final currentWeekSpend = container.read(currentWeekExpensesProvider);
      expect(currentWeekSpend, 12000);
    });

    test('clamps pre-start expense dates into week 1', () {
      final budget = _buildBudget(
        startDate: DateTime(2026, 1, 10),
        durationWeeks: 10,
      );

      final expenses = <Expense>[
        _expense(
          id: 'pre-start',
          amount: 9000,
          date: DateTime(2026, 1, 3),
          weekNumber: null,
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          currentBudgetProvider.overrideWith((ref) => budget),
          allExpensesProvider.overrideWith((ref) => expenses),
          currentWeekNumberProvider.overrideWith((ref) => 1),
        ],
      );
      addTearDown(container.dispose);

      final currentWeekSpend = container.read(currentWeekExpensesProvider);
      expect(currentWeekSpend, 9000);
    });

    test('clamps far-future expense dates into final budget week', () {
      final budget = _buildBudget(
        startDate: DateTime(2026, 1, 1),
        durationWeeks: 4,
      );

      final expenses = <Expense>[
        _expense(
          id: 'future',
          amount: 7000,
          date: DateTime(2026, 2, 20),
          weekNumber: null,
        ),
      ];

      final container = ProviderContainer(
        overrides: [
          currentBudgetProvider.overrideWith((ref) => budget),
          allExpensesProvider.overrideWith((ref) => expenses),
          currentWeekNumberProvider.overrideWith((ref) => 4),
        ],
      );
      addTearDown(container.dispose);

      final currentWeekSpend = container.read(currentWeekExpensesProvider);
      expect(currentWeekSpend, 7000);
    });
  });
}

Budget _buildBudget({
  required DateTime startDate,
  required int durationWeeks,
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
    categoryAllocations: const {
      'food': 350000,
      'transport': 180000,
      'academic': 120000,
      'personal': 180000,
      'other': 170000,
    },
  );
}

Expense _expense({
  required String id,
  required double amount,
  required DateTime date,
  required int? weekNumber,
}) {
  return Expense(
    id: id,
    budgetId: 'budget-1',
    amount: amount,
    category: ExpenseCategory.food,
    date: date,
    weekNumber: weekNumber,
    note: null,
    createdAt: date,
  );
}
