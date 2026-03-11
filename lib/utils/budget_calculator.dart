import '../models/models.dart';

/// Encapsulates all budget calculation logic per the specification
class BudgetCalculator {
  // Default rates per spec
  static const double defaultSavingsRate = 0.05; // 5%
  static const double defaultEmergencyRate = 0.10; // 10%

  /// Step 1: Protect Savings FIRST
  static double calculateSavingsTotal(double totalMoney, double savingsRate) {
    return totalMoney * savingsRate;
  }

  /// Step 2: Protect Emergency Reserve
  static double calculateEmergencyTotal(double totalMoney, double emergencyRate) {
    return totalMoney * emergencyRate;
  }

  /// Step 3: Compute Spendable Money
  static double calculateSpendableMoney(
    double totalMoney,
    double savingsTotal,
    double emergencyTotal,
  ) {
    return totalMoney - savingsTotal - emergencyTotal;
  }

  /// Step 4: Calculate Weekly Budget
  static double calculateWeeklyBudget(
    double spendableMoney,
    int totalWeeks,
  ) {
    if (totalWeeks == 0) return 0;
    return spendableMoney / totalWeeks;
  }

  /// Estimate Weekly Living Costs
  static double calculateDailyFoodCost(
    double breakfast,
    double lunch,
    double dinner,
  ) {
    return breakfast + lunch + dinner;
  }

  static double calculateWeeklyFoodCost(double dailyFoodCost) {
    return dailyFoodCost * 7;
  }

  static double calculateWeeklyTransportCost(
    double tripCost,
    int tripsPerDay,
    int campusDaysPerWeek,
  ) {
    return tripCost * tripsPerDay * campusDaysPerWeek;
  }

  static double calculateWeeklyRequiredCost(
    double weeklyFood,
    double weeklyTransport,
    double weeklyAcademic,
  ) {
    return weeklyFood + weeklyTransport + weeklyAcademic;
  }

  /// Feasibility Check
  static bool isFeasible(double weeklyBudget, double weeklyRequired) {
    return weeklyBudget >= weeklyRequired;
  }

  static double calculateDifference(double weeklyBudget, double weeklyRequired) {
    return weeklyBudget - weeklyRequired;
  }

  /// Calculate minimum required weekly cost
  static double calculateMinimumWeeklyRequired(
    double? breakfastMin,
    double? lunchMin,
    double? dinnerMin,
    int? essentialTripsPerWeek,
    double tripCost,
    double? academicMin,
  ) {
    final dailyFoodMin = (breakfastMin ?? 0) + (lunchMin ?? 0) + (dinnerMin ?? 0);
    final weeklyFoodMin = dailyFoodMin * 7;
    final weeklyTransportMin = (essentialTripsPerWeek ?? 0) * tripCost;
    final academicMinVal = academicMin ?? 0;

    return weeklyFoodMin + weeklyTransportMin + academicMinVal;
  }

  /// Allocate remaining flexible money (Personal + Buffer)
  static Map<String, double> allocateFlexibleMoney(double remainingWeekly) {
    if (remainingWeekly <= 0) {
      return {'personal': 0, 'buffer': 0};
    }

    // 70-80% to personal, 20-30% to buffer (use 75-25 split)
    final personal = remainingWeekly * 0.75;
    final buffer = remainingWeekly * 0.25;

    return {'personal': personal, 'buffer': buffer};
  }

  /// Build full category allocations for the semester
  static Map<String, double> buildCategoryAllocations({
    required double emergencyTotal,
    required double savingsTotal,
    required double weeklyEssentialFood,
    required double weeklyEssentialTransport,
    required double weeklyEssentialAcademic,
    required double weeklyPersonal,
    required double weeklyBuffer,
    required int totalWeeks,
  }) {
    return {
      'emergency_reserve': emergencyTotal,
      'savings': savingsTotal,
      'essentials_food': weeklyEssentialFood * totalWeeks,
      'essentials_transport': weeklyEssentialTransport * totalWeeks,
      'essentials_academic': weeklyEssentialAcademic * totalWeeks,
      'personal': weeklyPersonal * totalWeeks,
      'safety_buffer': weeklyBuffer * totalWeeks,
    };
  }

  /// Validate allocations sum to total money
  static bool validateAllocations(
    Map<String, double> allocations,
    double totalMoney,
  ) {
    final sum = allocations.values.fold(0.0, (a, b) => a + b);
    // Allow small floating point tolerance
    return (sum - totalMoney).abs() < 0.01;
  }

  /// Calculate spending status given remaining balance and weekly budget
  static SpendingStatus calculateSpendingStatus(
    double weeklyBudgetRemaining,
    double weeklyBudget,
  ) {
    if (weeklyBudgetRemaining < 0) {
      return SpendingStatus.danger;
    }
    final percentageRemaining = weeklyBudgetRemaining / weeklyBudget;
    if (percentageRemaining < 0.1) {
      // Less than 10% remaining
      return SpendingStatus.caution;
    }
    return SpendingStatus.safe;
  }

  /// Calculate which week the budget will be depleted based on current spending rate
  static int? calculateProjectedDepletion(
    double currentTotalRemaining,
    double averageWeeklySpending,
    int currentWeek,
    int totalWeeks,
  ) {
    if (averageWeeklySpending <= 0) return null;

    final weeksUntilDepletion = currentTotalRemaining / averageWeeklySpending;
    final projectedWeek = currentWeek + weeksUntilDepletion.toInt();

    return projectedWeek > totalWeeks ? null : projectedWeek;
  }

  /// Determine which alert messages to show
  static List<String> calculateAlerts({
    required double weeklyBudgetRemaining,
    required double weeklyBudget,
    required double totalRemaining,
    required int currentWeek,
    required int totalWeeks,
    required double averageWeeklySpending,
  }) {
    final alerts = <String>[];

    // Alert if over weekly budget
    if (weeklyBudgetRemaining < 0) {
      final overAmount = (weeklyBudgetRemaining.abs()).toStringAsFixed(0);
      alerts.add('⚠️ You\'ve exceeded this week\'s budget by $overAmount TZS.');
    }

    // Alert if close to weekly limit
    final weeklyPercentageUsed = (weeklyBudget - weeklyBudgetRemaining) / weeklyBudget;
    if (weeklyPercentageUsed > 0.63 && weeklyPercentageUsed < 1.0) {
      final percentage = (weeklyPercentageUsed * 100).toStringAsFixed(0);
      alerts.add('⚡ You\'ve spent $percentage% of your weekly food budget. Slow down a bit.');
    }

    // Alert if on track to run out early
    final projectedDepletion = calculateProjectedDepletion(
      totalRemaining,
      averageWeeklySpending,
      currentWeek,
      totalWeeks,
    );
    if (projectedDepletion != null && projectedDepletion < totalWeeks) {
      alerts.add('📉 At current rate, budget will be depleted by week $projectedDepletion.');
    }

    // Alert if nearly run out
    if (weeklyBudgetRemaining < weeklyBudget * 0.1) {
      alerts.add('🚨 Less than 10% of weekly budget remaining. Spend carefully.');
    }

    return alerts;
  }
}
