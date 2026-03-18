import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/budget_service.dart';
import '../services/expense_service.dart';
import '../utils/budget_calculator.dart';
import '../utils/variance_analyzer.dart';

// ============ App Settings Providers ============

class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _themeModeKey = 'app_theme_mode';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  ThemeMode build() {
    _restoreThemeMode();
    return ThemeMode.system;
  }

  Future<void> _restoreThemeMode() async {
    final raw = await _storage.read(key: _themeModeKey);
    if (raw == null) return;

    switch (raw) {
      case 'light':
        state = ThemeMode.light;
        break;
      case 'dark':
        state = ThemeMode.dark;
        break;
      default:
        state = ThemeMode.system;
        break;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await _storage.write(key: _themeModeKey, value: mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class SemesterWeeksNotifier extends Notifier<int> {
  static const _semesterWeeksKey = 'default_semester_weeks';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  int build() {
    _restoreSemesterWeeks();
    return 15;
  }

  Future<void> _restoreSemesterWeeks() async {
    final raw = await _storage.read(key: _semesterWeeksKey);
    if (raw == null) return;

    final parsed = int.tryParse(raw);
    if (parsed == null) return;

    state = parsed.clamp(4, 52);
  }

  Future<void> setSemesterWeeks(int weeks) async {
    final normalized = weeks.clamp(4, 52);
    state = normalized;
    await _storage.write(key: _semesterWeeksKey, value: '$normalized');
  }
}

final semesterWeeksProvider = NotifierProvider<SemesterWeeksNotifier, int>(
  SemesterWeeksNotifier.new,
);

class WeeklySummaryAcknowledgementNotifier extends AsyncNotifier<String?> {
  static const _weeklySummaryKey = 'weekly_summary_acknowledged';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  Future<String?> build() async {
    return _storage.read(key: _weeklySummaryKey);
  }

  Future<void> markShown({
    required String budgetId,
    required int currentWeek,
  }) async {
    final token = '$budgetId:$currentWeek';
    state = AsyncValue.data(token);
    await _storage.write(key: _weeklySummaryKey, value: token);
  }
}

final weeklySummaryAcknowledgementProvider =
    AsyncNotifierProvider<WeeklySummaryAcknowledgementNotifier, String?>(
  WeeklySummaryAcknowledgementNotifier.new,
);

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
    ref.read(lastBudgetCarryoverProvider.notifier).state = null;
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

final isAdminProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.isAdmin ?? false;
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
    try {
      final result = await BudgetService.instance.createBudget(inputs);
      ref.read(lastBudgetCarryoverProvider.notifier).state = result.carryover;
      state = AsyncValue.data(result.budget);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final currentBudgetNotifierProvider =
    AsyncNotifierProvider<CurrentBudgetNotifier, Budget?>(
        CurrentBudgetNotifier.new);

/// Synchronous view of the current budget (null while loading / not set).
final currentBudgetProvider = Provider<Budget?>((ref) {
  return ref.watch(currentBudgetNotifierProvider).valueOrNull;
});

/// Stores the raw carry-over block returned by the backend when a new budget
/// is created. Reset to null on logout. Used by [FeasibilityCheckScreen].
final lastBudgetCarryoverProvider =
    StateProvider<Map<String, dynamic>?>((ref) => null);

/// Preview carry-over amounts before final budget creation.
///
/// This is shown on the feasibility screen so users can see exactly what will
/// be applied from the currently active budget when they submit.
final budgetCarryoverPreviewProvider =
    FutureProvider<Map<String, dynamic>?>((ref) async {
  final inputs = ref.watch(budgetSetupInputsProvider);
  final previousBudget = ref.watch(currentBudgetProvider);

  if (inputs == null || previousBudget == null) return null;

  final savingsCarriedForward = previousBudget.savingsTotal;
  final withdrawals = await ExpenseService.instance.getEmergencyWithdrawals(
    budgetId: previousBudget.id,
  );
  final totalEmergencyWithdrawals =
      withdrawals.fold<double>(0.0, (sum, w) => sum + w.amount);
  final emergencyCarriedForward =
      (previousBudget.emergencyTotal - totalEmergencyWithdrawals)
          .clamp(0, double.infinity)
          .toDouble();

  if (savingsCarriedForward <= 0 && emergencyCarriedForward <= 0) {
    return null;
  }

  final applyToTotal = inputs.includeCarryoverInTotal;
  final adjustedTotalMoney = applyToTotal
      ? inputs.totalMoney + savingsCarriedForward + emergencyCarriedForward
      : inputs.totalMoney;
  final adjustedSavingsFund = applyToTotal
      ? inputs.savingsFloor + savingsCarriedForward
      : inputs.savingsFloor;
  final adjustedEmergencyFund = applyToTotal
      ? inputs.emergencyFloor + emergencyCarriedForward
      : inputs.emergencyFloor;

  return {
    'applied': true,
    'applied_to_total': applyToTotal,
    'input_total_money': inputs.totalMoney,
    'adjusted_total_money': adjustedTotalMoney,
    'adjusted_savings_fund': adjustedSavingsFund,
    'adjusted_emergency_fund': adjustedEmergencyFund,
    'savings_carried_forward': savingsCarriedForward,
    'emergency_carried_forward': emergencyCarriedForward,
    'total_emergency_withdrawals': totalEmergencyWithdrawals,
    'is_preview': true,
  };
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
  final budget = ref.watch(currentBudgetProvider);
  if (budget != null) return budget.savingsTotal;

  final totalMoney = ref.watch(budgetTotalMoneyProvider);
  return BudgetCalculator.calculateSavingsTotal(
    totalMoney,
    BudgetCalculator.defaultSavingsRate,
  );
});

final calculatedEmergencyTotalProvider = Provider<double>((ref) {
  final budget = ref.watch(currentBudgetProvider);
  if (budget != null) return budget.emergencyTotal;

  final totalMoney = ref.watch(budgetTotalMoneyProvider);
  return BudgetCalculator.calculateEmergencyTotal(
    totalMoney,
    BudgetCalculator.defaultEmergencyRate,
  );
});

final calculatedSpendableMoneyProvider = Provider<double>((ref) {
  final budget = ref.watch(currentBudgetProvider);
  if (budget != null) return budget.spendableMoney;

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
  final budget = ref.watch(currentBudgetProvider);
  if (budget != null) return budget.weeklyBudget;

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

  Future<void> updateExpense({
    required String expenseId,
    required double amount,
    required ExpenseCategory category,
    required String note,
    DateTime? date,
  }) async {
    final updated = await ExpenseService.instance.updateExpense(
      expenseId: expenseId,
      amount: amount,
      category: category,
      note: note,
      date: date,
    );

    final current = List<Expense>.from(state.valueOrNull ?? const <Expense>[]);
    final index = current.indexWhere((e) => e.id == expenseId);

    if (index >= 0) {
      current[index] = updated;
    } else {
      current.add(updated);
    }

    state = AsyncValue.data(current);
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

typedef BudgetPeriodStatus = ({
  int currentWeek,
  int totalWeeks,
  int daysUntilEnd,
  bool isFinalWeek,
  bool isExpired,
});

typedef WeeklyTransitionSummary = ({
  int currentWeek,
  int completedWeek,
  double spent,
  double weeklyBudget,
  bool wasOverBudget,
});

final currentWeekNumberProvider = Provider<int>((ref) {
  final budget = ref.watch(currentBudgetProvider);
  if (budget == null) return 1;
  return _getWeekNumber(DateTime.now(), budget.startDate, budget.durationWeeks);
});

final budgetPeriodStatusProvider = Provider<BudgetPeriodStatus?>((ref) {
  final budget = ref.watch(currentBudgetProvider);
  if (budget == null) return null;

  final currentWeek = ref.watch(currentWeekNumberProvider);
  final totalWeeks = budget.durationWeeks <= 0 ? 1 : budget.durationWeeks;

  final today = DateTime.now();
  final normalizedToday = DateTime(today.year, today.month, today.day);
  final normalizedEnd = DateTime(
    budget.endDate.year,
    budget.endDate.month,
    budget.endDate.day,
  );

  final daysUntilEnd = normalizedEnd.difference(normalizedToday).inDays;
  final boundedCurrentWeek = currentWeek.clamp(1, totalWeeks).toInt();

  return (
    currentWeek: boundedCurrentWeek,
    totalWeeks: totalWeeks,
    daysUntilEnd: daysUntilEnd,
    isFinalWeek: boundedCurrentWeek >= totalWeeks,
    isExpired: daysUntilEnd < 0,
  );
});

final weeklyTransitionSummaryProvider =
    Provider<WeeklyTransitionSummary?>((ref) {
  final budget = ref.watch(currentBudgetProvider);
  if (budget == null) return null;

  final currentWeek = ref.watch(currentWeekNumberProvider);
  if (currentWeek <= 1) return null;

  final acknowledgement =
      ref.watch(weeklySummaryAcknowledgementProvider).valueOrNull;
  final expectedToken = '${budget.id}:$currentWeek';
  if (acknowledgement == expectedToken) return null;

  final expenses = ref.watch(allExpensesProvider);
  final completedWeek = (currentWeek - 1).clamp(1, budget.durationWeeks);
  final spent = expenses
      .where(
        (expense) =>
            (expense.weekNumber ??
                _getWeekNumber(
                  expense.date,
                  budget.startDate,
                  budget.durationWeeks,
                )) ==
            completedWeek,
      )
      .fold<double>(0.0, (sum, expense) => sum + expense.amount);

  return (
    currentWeek: currentWeek,
    completedWeek: completedWeek,
    spent: spent,
    weeklyBudget: budget.weeklyBudget,
    wasOverBudget: budget.weeklyBudget > 0 && spent > budget.weeklyBudget,
  );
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
  final total = ref.watch(calculatedSpendableMoneyProvider);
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

// ============ Protected Funds Providers ============

class EmergencyWithdrawalsNotifier
    extends AsyncNotifier<List<EmergencyWithdrawal>> {
  @override
  Future<List<EmergencyWithdrawal>> build() async {
    final budget = ref.watch(currentBudgetProvider);
    if (budget == null) return [];
    return ExpenseService.instance.getEmergencyWithdrawals(budgetId: budget.id);
  }

  Future<void> recordWithdrawal({
    required String budgetId,
    required double amount,
    required WithdrawalReason reason,
    String? notes,
  }) async {
    final withdrawal = await ExpenseService.instance.recordEmergencyWithdrawal(
      budgetId: budgetId,
      amount: amount,
      reason: reason,
      notes: notes,
    );
    state = AsyncValue.data([...state.valueOrNull ?? [], withdrawal]);
  }
}

final emergencyWithdrawalsProvider = AsyncNotifierProvider<
    EmergencyWithdrawalsNotifier, List<EmergencyWithdrawal>>(
  EmergencyWithdrawalsNotifier.new,
);

/// Available emergency fund (current balance minus total withdrawals).
final availableEmergencyFundProvider = Provider<double>((ref) {
  final budget = ref.watch(currentBudgetProvider);
  final withdrawals = ref.watch(emergencyWithdrawalsProvider);

  if (budget == null) return 0;
  if (withdrawals.isLoading) return budget.emergencyTotal;

  final totalWithdrawn =
      (withdrawals.valueOrNull ?? []).fold(0.0, (sum, w) => sum + w.amount);
  return (budget.emergencyTotal - totalWithdrawn).clamp(0, double.infinity);
});

/// Emergency fund headroom above the floor.
final emergencyFundHeadroomProvider = Provider<double>((ref) {
  final budget = ref.watch(currentBudgetProvider);
  final available = ref.watch(availableEmergencyFundProvider);

  if (budget == null) return 0;
  return (available - budget.emergencyFloor).clamp(0, double.infinity);
});

/// Whether emergency fund can be withdrawn from (headroom > 0).
final canWithdrawFromEmergencyProvider = Provider<bool>((ref) {
  final headroom = ref.watch(emergencyFundHeadroomProvider);
  return headroom > 0;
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
