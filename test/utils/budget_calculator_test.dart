import 'package:flutter_test/flutter_test.dart';
import 'package:student_budget_manager/models/models.dart';
import 'package:student_budget_manager/utils/budget_calculator.dart';

void main() {
  group('BudgetCalculator', () {
    test('calculates protection amounts and weekly budget in sequence', () {
      const totalMoney = 1000000.0;
      const weeks = 10;

      final savings = BudgetCalculator.calculateSavingsTotal(totalMoney, 0.05);
      final emergency =
          BudgetCalculator.calculateEmergencyTotal(totalMoney, 0.10);
      final spendable = BudgetCalculator.calculateSpendableMoney(
        totalMoney,
        savings,
        emergency,
      );
      final weekly = BudgetCalculator.calculateWeeklyBudget(spendable, weeks);

      expect(savings, 50000.0);
      expect(emergency, 100000.0);
      expect(spendable, 850000.0);
      expect(weekly, 85000.0);
    });

    test('returns 0 weekly budget when duration weeks is 0', () {
      final weekly = BudgetCalculator.calculateWeeklyBudget(500000, 0);
      expect(weekly, 0);
    });

    test('calculates weekly required and minimum weekly required costs', () {
      final dailyFood =
          BudgetCalculator.calculateDailyFoodCost(1000, 2000, 3000);
      final weeklyFood = BudgetCalculator.calculateWeeklyFoodCost(dailyFood);
      final weeklyTransport =
          BudgetCalculator.calculateWeeklyTransportCost(500, 2, 5);
      final weeklyRequired = BudgetCalculator.calculateWeeklyRequiredCost(
        weeklyFood,
        weeklyTransport,
        2500,
      );

      final minimumWeekly = BudgetCalculator.calculateMinimumWeeklyRequired(
        1000,
        2000,
        3000,
        8,
        500,
        2500,
      );

      expect(dailyFood, 6000);
      expect(weeklyFood, 42000);
      expect(weeklyTransport, 5000);
      expect(weeklyRequired, 49500);
      expect(minimumWeekly, 48500);
    });

    test('allocates flexible money with 75/25 split and clamps non-positive',
        () {
      final split = BudgetCalculator.allocateFlexibleMoney(2000);
      final none = BudgetCalculator.allocateFlexibleMoney(0);

      expect(split['personal'], 1500);
      expect(split['buffer'], 500);
      expect(none['personal'], 0);
      expect(none['buffer'], 0);
    });

    test('builds category allocations that validate to total money', () {
      final allocations = BudgetCalculator.buildCategoryAllocations(
        emergencyTotal: 100000,
        savingsTotal: 50000,
        weeklyEssentialFood: 40000,
        weeklyEssentialTransport: 10000,
        weeklyEssentialAcademic: 5000,
        weeklyPersonal: 20000,
        weeklyBuffer: 10000,
        totalWeeks: 10,
      );

      final isValid =
          BudgetCalculator.validateAllocations(allocations, 1000000);

      expect(isValid, isTrue);
      expect(allocations['savings'], 50000);
      expect(allocations['emergency_reserve'], 100000);
      expect(allocations['personal'], 200000);
    });

    test('detects invalid allocation totals', () {
      final invalid = <String, double>{
        'savings': 100,
        'emergency_reserve': 200,
      };

      expect(BudgetCalculator.validateAllocations(invalid, 1000), isFalse);
    });

    test('calculates feasibility and difference correctly', () {
      expect(BudgetCalculator.isFeasible(1000, 999), isTrue);
      expect(BudgetCalculator.isFeasible(1000, 1001), isFalse);
      expect(BudgetCalculator.calculateDifference(1000, 900), 100);
    });

    test('returns spending status for safe, caution, and danger states', () {
      final safe = BudgetCalculator.calculateSpendingStatus(500, 1000);
      final caution = BudgetCalculator.calculateSpendingStatus(99, 1000);
      final danger = BudgetCalculator.calculateSpendingStatus(-1, 1000);

      expect(safe, SpendingStatus.safe);
      expect(caution, SpendingStatus.caution);
      expect(danger, SpendingStatus.danger);
    });

    test('projects depletion week when spend rate depletes before end', () {
      final projected = BudgetCalculator.calculateProjectedDepletion(
        2000,
        1000,
        2,
        10,
      );

      expect(projected, 4);
    });

    test('returns null projection for invalid or non-depleting scenarios', () {
      final noRate = BudgetCalculator.calculateProjectedDepletion(
        2000,
        0,
        2,
        10,
      );
      final afterEnd = BudgetCalculator.calculateProjectedDepletion(
        10000,
        1000,
        8,
        10,
      );

      expect(noRate, isNull);
      expect(afterEnd, isNull);
    });

    test('generates progressive warnings when spending trend is risky', () {
      final alerts = BudgetCalculator.calculateAlerts(
        weeklyBudgetRemaining: 300,
        weeklyBudget: 1000,
        totalRemaining: 2000,
        currentWeek: 2,
        totalWeeks: 10,
        averageWeeklySpending: 1000,
      );

      expect(alerts.length, 2);
      expect(alerts.any((a) => a.contains('70% of your weekly food budget')),
          isTrue);
      expect(alerts.any((a) => a.contains('depleted by week 4')), isTrue);
    });

    test('generates over-budget and low-remaining alerts', () {
      final alerts = BudgetCalculator.calculateAlerts(
        weeklyBudgetRemaining: -50,
        weeklyBudget: 1000,
        totalRemaining: 500,
        currentWeek: 5,
        totalWeeks: 10,
        averageWeeklySpending: 100,
      );

      expect(alerts.length, 2);
      expect(
          alerts.any((a) => a.contains('exceeded this week\'s budget by 50')),
          isTrue);
      expect(alerts.any((a) => a.contains('Less than 10% of weekly budget')),
          isTrue);
    });
  });
}
