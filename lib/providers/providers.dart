import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/budget_service.dart';
import '../services/expense_service.dart';
import '../utils/budget_calculator.dart';
import '../utils/variance_analyzer.dart';

// ============ Auth Providers ============

/// AsyncNotifier that owns auth state and exposes login/register/logout.
class AuthNotifier extends AsyncNotifier<User?> {
  @override
  Future<User?> build() => AuthService.instance.restoreSession();

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final result = await AuthService.instance.login(
        email: email,
        password: password,
      );
      return result.user;
    });
  }

  Future<void> register(
    String name,
    String email,
    String password,
    String confirmPassword,
  ) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final result = await AuthService.instance.register(
        name: name,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      );
      return result.user;
    });
  }

  Future<void> logout() async {
    await AuthService.instance.logout();
    state = const AsyncValue.data(null);
    // Invalidate dependent providers.
    ref.invalidate(currentBudgetNotifierProvider);
    ref.invalidate(expensesNotifierProvider);
  }
}

final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, User?>(AuthNotifier.new);

/// Synchronous view of the current user (null while loading / unauthenticated).
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authNotifierProvider).valueOrNull;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider) != null;
});

// ============ Budget Providers ============

/// AsyncNotifier that fetches / creates the active budget.
class CurrentBudgetNotifier extends AsyncNotifier<Budget?> {
  @override
  Future<Budget?> build() async {
    final user = ref.watch(currentUserProvider);
    if (user == null) return null;
    return BudgetService.instance.getCurrentBudget();
  }

  Future<void> createBudget(BudgetSetupInputs inputs) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => BudgetService.instance.createBudget(inputs),
    );
  }
}

final currentBudgetNotifierProvider =
    AsyncNotifierProvider<CurrentBudgetNotifier, Budget?>(
        CurrentBudgetNotifier.new);

/// Synchronous view of the current budget (null while loading / not set).
final currentBudgetProvider = Provider<Budget?>((ref) {
  return ref.watch(currentBudgetNotifierProvider).valueOrNull;
});

final budgetSetupInputsProvider = StateProvider<BudgetSetupInputs?>((ref) {
  return null;
});

// Step 1: Total Money
final budgetTotalMoneyProvider = StateProvider<double>((ref) {
  // Prefer real budget data if it exists.
  final budget = ref.watch(currentBudgetProvider);
  if (budget != null) return budget.totalMoney;
  final inputs = ref.watch(budgetSetupInputsProvider);
  return inputs?.totalMoney ?? 0;
});

// Step 2: Duration in weeks
final budgetDurationWeeksProvider = StateProvider<int>((ref) {
  final budget = ref.watch(currentBudgetProvider);
  if (budget != null) return budget.durationWeeks;
  final inputs = ref.watch(budgetSetupInputsProvider);
  return inputs?.durationWeeks ?? 10;
});

// Step 3: Living costs
final breakfastCostProvider = StateProvider<double>((ref) {
  final inputs = ref.watch(budgetSetupInputsProvider);
  return inputs?.breakfastCost ?? 2000;
});

final lunchCostProvider = StateProvider<double>((ref) {
  final inputs = ref.watch(budgetSetupInputsProvider);
  return inputs?.lunchCost ?? 4500;
});

final dinnerCostProvider = StateProvider<double>((ref) {
  final inputs = ref.watch(budgetSetupInputsProvider);
  return inputs?.dinnerCost ?? 3500;
});

final transportCostPerTripProvider = StateProvider<double>((ref) {
  final inputs = ref.watch(budgetSetupInputsProvider);
  return inputs?.transportCostPerTrip ?? 800;
});

final campusDaysPerWeekProvider = StateProvider<int>((ref) {
  final inputs = ref.watch(budgetSetupInputsProvider);
  return inputs?.campusDaysPerWeek ?? 4;
});

final academicWeeklyEstimateProvider = StateProvider<double>((ref) {
  final inputs = ref.watch(budgetSetupInputsProvider);
  return inputs?.academicWeeklyEstimate ?? 7000;
});

// Minimums
final breakfastMinProvider = StateProvider<double?>((ref) {
  final inputs = ref.watch(budgetSetupInputsProvider);
  return inputs?.breakfastMin;
});

final lunchMinProvider = StateProvider<double?>((ref) {
  final inputs = ref.watch(budgetSetupInputsProvider);
  return inputs?.lunchMin;
});

final dinnerMinProvider = StateProvider<double?>((ref) {
  final inputs = ref.watch(budgetSetupInputsProvider);
  return inputs?.dinnerMin;
});

// ============ Calculated Values Providers ============

final calculatedSavingsTotalProvider = Provider<double>((ref) {
  final totalMoney = ref.watch(budgetTotalMoneyProvider);
  return BudgetCalculator.calculateSavingsTotal(
    totalMoney,
    BudgetCalculator.defaultSavingsRate,
  );
});

final calculatedEmergencyTotalProvider = Provider<double>((ref) {
  final totalMoney = ref.watch(budgetTotalMoneyProvider);
  return BudgetCalculator.calculateEmergencyTotal(
    totalMoney,
    BudgetCalculator.defaultEmergencyRate,
  );
});

final calculatedSpendableMoneyProvider = Provider<double>((ref) {
  final totalMoney = ref.watch(budgetTotalMoneyProvider);
  final savings = ref.watch(calculatedSavingsTotalProvider);
  final emergency = ref.watch(calculatedEmergencyTotalProvider);
  return BudgetCalculator.calculateSpendableMoney(
    totalMoney,
    savings,
    emergency,
  );
});

final calculatedWeeklyBudgetProvider = Provider<double>((ref) {
  final spendable = ref.watch(calculatedSpendableMoneyProvider);
  final weeks = ref.watch(budgetDurationWeeksProvider);
  return BudgetCalculator.calculateWeeklyBudget(spendable, weeks);
});

final calculatedWeeklyFoodProvider = Provider<double>((ref) {
  final breakfast = ref.watch(breakfastCostProvider);
  final lunch = ref.watch(lunchCostProvider);
  final dinner = ref.watch(dinnerCostProvider);
  final daily =
      BudgetCalculator.calculateDailyFoodCost(breakfast, lunch, dinner);
  return BudgetCalculator.calculateWeeklyFoodCost(daily);
});

final calculatedWeeklyTransportProvider = Provider<double>((ref) {
  final tripCost = ref.watch(transportCostPerTripProvider);
  final campusDays = ref.watch(campusDaysPerWeekProvider);
  return BudgetCalculator.calculateWeeklyTransportCost(tripCost, 2, campusDays);
});

final calculatedWeeklyRequiredProvider = Provider<double>((ref) {
  final food = ref.watch(calculatedWeeklyFoodProvider);
  final transport = ref.watch(calculatedWeeklyTransportProvider);
  final academic = ref.watch(academicWeeklyEstimateProvider);
  return BudgetCalculator.calculateWeeklyRequiredCost(
      food, transport, academic);
});

final feasibilityCheckProvider = Provider<bool>((ref) {
  final weeklyBudget = ref.watch(calculatedWeeklyBudgetProvider);
  final weeklyRequired = ref.watch(calculatedWeeklyRequiredProvider);
  return BudgetCalculator.isFeasible(weeklyBudget, weeklyRequired);
});

final budgetDifferenceProvider = Provider<double>((ref) {
  final weeklyBudget = ref.watch(calculatedWeeklyBudgetProvider);
  final weeklyRequired = ref.watch(calculatedWeeklyRequiredProvider);
  return BudgetCalculator.calculateDifference(weeklyBudget, weeklyRequired);
});

// ============ Expense Providers ============

/// AsyncNotifier that owns the expense list with add/delete support.
class ExpensesNotifier extends AsyncNotifier<List<Expense>> {
  @override
  Future<List<Expense>> build() async {
    final budget = ref.watch(currentBudgetProvider);
    if (budget == null) return [];
    return ExpenseService.instance.getExpenses(budgetId: budget.id);
  }

  Future<void> addExpense({
    required String budgetId,
    required double amount,
    required ExpenseCategory category,
    String? note,
    DateTime? date,
  }) async {
    final expense = await ExpenseService.instance.addExpense(
      budgetId: budgetId,
      amount: amount,
      category: category,
      note: note,
      date: date,
    );
    state = AsyncValue.data([...state.valueOrNull ?? [], expense]);
  }

  Future<void> deleteExpense(String expenseId) async {
    await ExpenseService.instance.deleteExpense(expenseId);
    state = AsyncValue.data(
      (state.valueOrNull ?? []).where((e) => e.id != expenseId).toList(),
    );
  }
}

final expensesNotifierProvider =
    AsyncNotifierProvider<ExpensesNotifier, List<Expense>>(
        ExpensesNotifier.new);

/// Synchronous view of all expenses (empty list while loading).
final allExpensesProvider = Provider<List<Expense>>((ref) {
  return ref.watch(expensesNotifierProvider).valueOrNull ?? [];
});

final expensesByCategoryProvider =
    Provider<Map<ExpenseCategory, List<Expense>>>((ref) {
  final expenses = ref.watch(allExpensesProvider);
  final grouped = <ExpenseCategory, List<Expense>>{};

  for (final expense in expenses) {
    if (!grouped.containsKey(expense.category)) {
      grouped[expense.category] = [];
    }
    grouped[expense.category]!.add(expense);
  }

  return grouped;
});

final totalExpensesProvider = Provider<double>((ref) {
  final expenses = ref.watch(allExpensesProvider);
  return expenses.fold(0.0, (sum, e) => sum + e.amount);
});

// ============ Dashboard Providers ============

final currentWeekNumberProvider = Provider<int>((ref) {
  final budget = ref.watch(currentBudgetProvider);
  if (budget == null) return 1;
  return _getWeekNumber(DateTime.now(), budget.startDate, budget.durationWeeks);
});

final currentWeekExpensesProvider = Provider<double>((ref) {
  final expenses = ref.watch(allExpensesProvider);
  final budget = ref.watch(currentBudgetProvider);
  if (budget == null) return 0;

  final currentWeek = ref.watch(currentWeekNumberProvider);
  final weekExpenses = expenses
      .where(
        (e) =>
            (e.weekNumber ??
                _getWeekNumber(
                    e.date, budget.startDate, budget.durationWeeks)) ==
            currentWeek,
      )
      .fold(0.0, (sum, e) => sum + e.amount);
  return weekExpenses;
});

final weeklyRemainingSpendinProvider = Provider<double>((ref) {
  final weeklyBudget = ref.watch(calculatedWeeklyBudgetProvider);
  final weeklySpent = ref.watch(currentWeekExpensesProvider);
  return weeklyBudget - weeklySpent;
});

final totalRemainingProvider = Provider<double>((ref) {
  final total = ref.watch(budgetTotalMoneyProvider);
  final spent = ref.watch(totalExpensesProvider);
  return total - spent;
});

final spendingStatusProvider = Provider<SpendingStatus>((ref) {
  final weeklyRemaining = ref.watch(weeklyRemainingSpendinProvider);
  final weeklyBudget = ref.watch(calculatedWeeklyBudgetProvider);
  return BudgetCalculator.calculateSpendingStatus(
      weeklyRemaining, weeklyBudget);
});

// Category summaries
final categorySummariesProvider =
    Provider<Map<ExpenseCategory, CategorySummary>>((ref) {
  final expenses = ref.watch(allExpensesProvider);
  final budget = ref.watch(currentBudgetProvider);

  if (budget == null) return {};

  final summaries = <ExpenseCategory, CategorySummary>{};

  for (final category in ExpenseCategory.values) {
    final categoryExpenses =
        expenses.where((e) => e.category == category).toList();
    final spent = categoryExpenses.fold(0.0, (sum, e) => sum + e.amount);
    final allocated = budget.categoryAllocations[category.name] ?? 0;
    final remaining = allocated - spent;

    summaries[category] = CategorySummary(
      category: category,
      totalSpent: spent,
      allocated: allocated,
      remaining: remaining,
      period: DateTime.now(),
    );
  }

  return summaries;
});

// Planned-vs-actual variance over recent weeks.
final categoryVarianceProvider =
    Provider<Map<ExpenseCategory, CategoryVariance>>((ref) {
  final budget = ref.watch(currentBudgetProvider);
  if (budget == null) return {};

  final expenses = ref.watch(allExpensesProvider);
  final currentWeek = ref.watch(currentWeekNumberProvider);

  return VarianceAnalyzer.analyzeVariance(
    expenses: expenses,
    budget: budget,
    currentWeek: currentWeek,
    weeksOfHistory: 4,
  );
});

// Internal tolerance derived from real spending patterns.
final adaptiveEpsilonProvider = Provider<double>((ref) {
  final budget = ref.watch(currentBudgetProvider);
  if (budget == null) return 0;

  final expenses = ref.watch(allExpensesProvider);
  // Require enough history before applying adaptive tolerance.
  if (expenses.length < 15) return 0;

  final variances = ref.watch(categoryVarianceProvider);

  return VarianceAnalyzer.calculateAdaptiveEpsilon(
    variances: variances,
    weeklyBudgetCap: budget.weeklyBudget,
  );
});

// Binary feasibility with optional internal tolerance.
final enhancedFeasibilityCheckProvider = Provider<bool>((ref) {
  final difference = ref.watch(budgetDifferenceProvider);
  final epsilon = ref.watch(adaptiveEpsilonProvider);
  return difference >= -epsilon;
});

final budgetAdjustmentRecommendationsProvider =
    Provider<List<BudgetAdjustmentRecommendation>>((ref) {
  final variances = ref.watch(categoryVarianceProvider);
  if (variances.isEmpty) return const [];

  final patterns = VarianceAnalyzer.detectPatterns(variances);

  return VarianceAnalyzer.generateRecommendations(
    variances: variances,
    patterns: patterns,
  );
});

// ============ Helper Functions ============

int _getWeekNumber(DateTime date, DateTime budgetStartDate, int durationWeeks) {
  final normalizedDate = DateTime(date.year, date.month, date.day);
  final normalizedStart = DateTime(
    budgetStartDate.year,
    budgetStartDate.month,
    budgetStartDate.day,
  );

  final diffDays = normalizedDate.difference(normalizedStart).inDays;
  final week = diffDays < 0 ? 1 : (diffDays ~/ 7) + 1;

  if (durationWeeks <= 0) return week <= 0 ? 1 : week;
  return week.clamp(1, durationWeeks);
}
