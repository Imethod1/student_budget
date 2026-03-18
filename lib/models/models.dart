import 'package:equatable/equatable.dart';

// ============ User ============
class User extends Equatable {
  final String id;
  final String fullName;
  final String email;
  final String role;
  final bool isAdmin;
  final DateTime registeredAt;
  final DateTime? lastLogin;
  final bool isActive;

  const User({
    required this.id,
    required this.fullName,
    required this.email,
    this.role = 'student',
    this.isAdmin = false,
    required this.registeredAt,
    this.lastLogin,
    this.isActive = true,
  });

  @override
  List<Object?> get props =>
      [id, fullName, email, role, isAdmin, registeredAt, lastLogin, isActive];

  factory User.fromJson(Map<String, dynamic> json) {
    final parsedRole =
        (json['role'] ?? json['user_role'] ?? 'student').toString();
    final parsedIsAdmin = (json['is_admin'] == true) ||
        (json['isAdmin'] == true) ||
        parsedRole == 'super_admin' ||
        parsedRole == 'support_admin';

    return User(
      id: json['id'].toString(),
      fullName: (json['name'] ?? json['full_name'] ?? '') as String,
      email: json['email'] as String,
      role: parsedRole,
      isAdmin: parsedIsAdmin,
      registeredAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      lastLogin: json['last_login'] != null
          ? DateTime.parse(json['last_login'] as String)
          : null,
      isActive: (json['status'] == 'active') || (json['is_active'] == true),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': fullName,
        'email': email,
        'role': role,
        'is_admin': isAdmin,
        'created_at': registeredAt.toIso8601String(),
        'last_login': lastLogin?.toIso8601String(),
        'status': isActive ? 'active' : 'inactive',
      };

  User copyWith({
    String? id,
    String? fullName,
    String? email,
    String? role,
    bool? isAdmin,
    DateTime? registeredAt,
    DateTime? lastLogin,
    bool? isActive,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role ?? this.role,
      isAdmin: isAdmin ?? this.isAdmin,
      registeredAt: registeredAt ?? this.registeredAt,
      lastLogin: lastLogin ?? this.lastLogin,
      isActive: isActive ?? this.isActive,
    );
  }
}

// ============ Budget ============
class Budget extends Equatable {
  final String id;
  final String userId;
  final double totalMoney;
  final int durationWeeks;
  final double savingsRate; // e.g., 0.05 for 5%
  final double emergencyRate; // e.g., 0.10 for 10%
  final double savingsFloor;
  final double emergencyFloor;
  final double? futureIncomeAmount;
  final int? futureIncomeWeek;
  final String? futureIncomeCertainty;
  final double savingsTotal;
  final double emergencyTotal;
  final double spendableMoney;
  final double weeklyBudget;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;
  final bool isFeasible;
  final String?
      feasibilityStatus; // 'feasible', 'solution_1', 'solution_2', etc.
  final Map<String, double> categoryAllocations; // Category -> TZS amount
  final double savingsCarriedForward; // Amount carried from previous budget
  final double emergencyCarriedForward; // Amount carried from previous budget
  final double totalEmergencyWithdrawals; // Total withdrawn from emergency fund

  const Budget({
    required this.id,
    required this.userId,
    required this.totalMoney,
    required this.durationWeeks,
    required this.savingsRate,
    required this.emergencyRate,
    required this.savingsFloor,
    required this.emergencyFloor,
    this.futureIncomeAmount,
    this.futureIncomeWeek,
    this.futureIncomeCertainty,
    required this.savingsTotal,
    required this.emergencyTotal,
    required this.spendableMoney,
    required this.weeklyBudget,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
    required this.isFeasible,
    this.feasibilityStatus,
    required this.categoryAllocations,
    this.savingsCarriedForward = 0,
    this.emergencyCarriedForward = 0,
    this.totalEmergencyWithdrawals = 0,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        totalMoney,
        durationWeeks,
        savingsRate,
        emergencyRate,
        savingsFloor,
        emergencyFloor,
        futureIncomeAmount,
        futureIncomeWeek,
        futureIncomeCertainty,
        savingsTotal,
        emergencyTotal,
        spendableMoney,
        weeklyBudget,
        startDate,
        endDate,
        createdAt,
        isFeasible,
        feasibilityStatus,
        categoryAllocations,
        savingsCarriedForward,
        emergencyCarriedForward,
        totalEmergencyWithdrawals,
      ];

  /// Build a [Budget] from a backend DB row (snake_case keys).
  factory Budget.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic v) => double.parse((v ?? 0).toString());
    int toInt(dynamic v) => int.parse((v ?? 0).toString());

    final total = toDouble(json['total_money']);
    final savings = toDouble(json['savings_fund']);
    final emergency = toDouble(json['emergency_fund']);
    final savingsFloor =
        json['min_savings'] != null ? toDouble(json['min_savings']) : savings;
    final emergencyFloor = json['min_emergency_fund'] != null
        ? toDouble(json['min_emergency_fund'])
        : emergency;
    final weeks = toInt(json['duration_weeks']);
    final spendable = total - savings - emergency;
    final createdAt = json['created_at'] != null
        ? DateTime.parse(json['created_at'] as String)
        : DateTime.now();
    final startDate = json['start_date'] != null
        ? DateTime.parse(json['start_date'] as String)
        : createdAt;
    final endDate = json['end_date'] != null
        ? DateTime.parse(json['end_date'] as String)
        : startDate.add(Duration(days: weeks * 7));

    return Budget(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      totalMoney: total,
      durationWeeks: weeks,
      savingsRate: total > 0 ? savings / total : 0.05,
      emergencyRate: total > 0 ? emergency / total : 0.10,
      savingsFloor: savingsFloor,
      emergencyFloor: emergencyFloor,
      futureIncomeAmount: json['future_income'] != null
          ? toDouble(json['future_income'])
          : null,
      futureIncomeWeek: json['future_income_week'] != null
          ? toInt(json['future_income_week'])
          : null,
      futureIncomeCertainty: json['future_income_certainty'] as String?,
      savingsTotal: savings,
      emergencyTotal: emergency,
      spendableMoney: spendable,
      weeklyBudget: weeks > 0 ? spendable / weeks : 0,
      startDate: startDate,
      endDate: endDate,
      createdAt: createdAt,
      isFeasible: json['is_feasible'] == true,
      feasibilityStatus: json['feasibility_solution_applied'] as String?,
      categoryAllocations: {
        'food': toDouble(json['food_allocation']),
        'transport': toDouble(json['transport_allocation']),
        'academic': toDouble(json['academic_allocation']),
        'personal': toDouble(json['personal_allocation']),
        'other': toDouble(json['other_allocation']),
      },
      savingsCarriedForward: json['savings_carried_forward'] != null
          ? toDouble(json['savings_carried_forward'])
          : 0,
      emergencyCarriedForward: json['emergency_carried_forward'] != null
          ? toDouble(json['emergency_carried_forward'])
          : 0,
      totalEmergencyWithdrawals: json['total_emergency_withdrawals'] != null
          ? toDouble(json['total_emergency_withdrawals'])
          : 0,
    );
  }

  Budget copyWith({
    String? id,
    String? userId,
    double? totalMoney,
    int? durationWeeks,
    double? savingsRate,
    double? emergencyRate,
    double? savingsFloor,
    double? emergencyFloor,
    double? futureIncomeAmount,
    int? futureIncomeWeek,
    String? futureIncomeCertainty,
    double? savingsTotal,
    double? emergencyTotal,
    double? spendableMoney,
    double? weeklyBudget,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? createdAt,
    bool? isFeasible,
    String? feasibilityStatus,
    Map<String, double>? categoryAllocations,
    double? savingsCarriedForward,
    double? emergencyCarriedForward,
    double? totalEmergencyWithdrawals,
  }) {
    return Budget(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      totalMoney: totalMoney ?? this.totalMoney,
      durationWeeks: durationWeeks ?? this.durationWeeks,
      savingsRate: savingsRate ?? this.savingsRate,
      emergencyRate: emergencyRate ?? this.emergencyRate,
      savingsFloor: savingsFloor ?? this.savingsFloor,
      emergencyFloor: emergencyFloor ?? this.emergencyFloor,
      futureIncomeAmount: futureIncomeAmount ?? this.futureIncomeAmount,
      futureIncomeWeek: futureIncomeWeek ?? this.futureIncomeWeek,
      futureIncomeCertainty:
          futureIncomeCertainty ?? this.futureIncomeCertainty,
      savingsTotal: savingsTotal ?? this.savingsTotal,
      emergencyTotal: emergencyTotal ?? this.emergencyTotal,
      spendableMoney: spendableMoney ?? this.spendableMoney,
      weeklyBudget: weeklyBudget ?? this.weeklyBudget,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      isFeasible: isFeasible ?? this.isFeasible,
      feasibilityStatus: feasibilityStatus ?? this.feasibilityStatus,
      categoryAllocations: categoryAllocations ?? this.categoryAllocations,
      savingsCarriedForward:
          savingsCarriedForward ?? this.savingsCarriedForward,
      emergencyCarriedForward:
          emergencyCarriedForward ?? this.emergencyCarriedForward,
      totalEmergencyWithdrawals:
          totalEmergencyWithdrawals ?? this.totalEmergencyWithdrawals,
    );
  }
}

// ============ Budget Setup Inputs (Intermediate) ============
class BudgetSetupInputs extends Equatable {
  final double totalMoney;
  final int durationWeeks;

  // Living costs
  final double breakfastCost;
  final double lunchCost;
  final double dinnerCost;
  final int mealsPerDay; // Usually 3
  final double transportCostPerTrip;
  final int tripsPerDay;
  final int campusDaysPerWeek;
  final double academicWeeklyEstimate;

  // Minimums
  final double? breakfastMin;
  final double? lunchMin;
  final double? dinnerMin;
  final int? essentialTripsPerWeek;
  final double? academicMin;

  // Protection floors
  final double savingsFloor;
  final double emergencyFloor;

  // Future income (optional)
  final double? futureIncomeAmount;
  final int? futureIncomeWeek;
  final String? futureIncomeCertainty; // 'very', 'somewhat', 'planning'

  // Carry-over behavior
  final bool includeCarryoverInTotal;

  const BudgetSetupInputs({
    required this.totalMoney,
    required this.durationWeeks,
    required this.breakfastCost,
    required this.lunchCost,
    required this.dinnerCost,
    required this.mealsPerDay,
    required this.transportCostPerTrip,
    required this.tripsPerDay,
    required this.campusDaysPerWeek,
    required this.academicWeeklyEstimate,
    this.breakfastMin,
    this.lunchMin,
    this.dinnerMin,
    this.essentialTripsPerWeek,
    this.academicMin,
    required this.savingsFloor,
    required this.emergencyFloor,
    this.futureIncomeAmount,
    this.futureIncomeWeek,
    this.futureIncomeCertainty,
    this.includeCarryoverInTotal = false,
  });

  @override
  List<Object?> get props => [
        totalMoney,
        durationWeeks,
        breakfastCost,
        lunchCost,
        dinnerCost,
        mealsPerDay,
        transportCostPerTrip,
        tripsPerDay,
        campusDaysPerWeek,
        academicWeeklyEstimate,
        breakfastMin,
        lunchMin,
        dinnerMin,
        essentialTripsPerWeek,
        academicMin,
        savingsFloor,
        emergencyFloor,
        futureIncomeAmount,
        futureIncomeWeek,
        futureIncomeCertainty,
        includeCarryoverInTotal,
      ];

  BudgetSetupInputs copyWith({
    double? totalMoney,
    int? durationWeeks,
    double? breakfastCost,
    double? lunchCost,
    double? dinnerCost,
    int? mealsPerDay,
    double? transportCostPerTrip,
    int? tripsPerDay,
    int? campusDaysPerWeek,
    double? academicWeeklyEstimate,
    double? breakfastMin,
    double? lunchMin,
    double? dinnerMin,
    int? essentialTripsPerWeek,
    double? academicMin,
    double? savingsFloor,
    double? emergencyFloor,
    double? futureIncomeAmount,
    int? futureIncomeWeek,
    String? futureIncomeCertainty,
    bool? includeCarryoverInTotal,
  }) {
    return BudgetSetupInputs(
      totalMoney: totalMoney ?? this.totalMoney,
      durationWeeks: durationWeeks ?? this.durationWeeks,
      breakfastCost: breakfastCost ?? this.breakfastCost,
      lunchCost: lunchCost ?? this.lunchCost,
      dinnerCost: dinnerCost ?? this.dinnerCost,
      mealsPerDay: mealsPerDay ?? this.mealsPerDay,
      transportCostPerTrip: transportCostPerTrip ?? this.transportCostPerTrip,
      tripsPerDay: tripsPerDay ?? this.tripsPerDay,
      campusDaysPerWeek: campusDaysPerWeek ?? this.campusDaysPerWeek,
      academicWeeklyEstimate:
          academicWeeklyEstimate ?? this.academicWeeklyEstimate,
      breakfastMin: breakfastMin ?? this.breakfastMin,
      lunchMin: lunchMin ?? this.lunchMin,
      dinnerMin: dinnerMin ?? this.dinnerMin,
      essentialTripsPerWeek:
          essentialTripsPerWeek ?? this.essentialTripsPerWeek,
      academicMin: academicMin ?? this.academicMin,
      savingsFloor: savingsFloor ?? this.savingsFloor,
      emergencyFloor: emergencyFloor ?? this.emergencyFloor,
      futureIncomeAmount: futureIncomeAmount ?? this.futureIncomeAmount,
      futureIncomeWeek: futureIncomeWeek ?? this.futureIncomeWeek,
      futureIncomeCertainty:
          futureIncomeCertainty ?? this.futureIncomeCertainty,
      includeCarryoverInTotal:
          includeCarryoverInTotal ?? this.includeCarryoverInTotal,
    );
  }
}

// ============ Expense ============
enum ExpenseCategory {
  food('Food', '🍽️'),
  transport('Transport', '🚌'),
  academic('Academic', '📚'),
  personal('Personal', '🎯'),
  other('Other', '➕');

  final String label;
  final String emoji;

  const ExpenseCategory(this.label, this.emoji);
}

class Expense extends Equatable {
  final String id;
  final String budgetId;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final int? weekNumber;
  final String? note;
  final DateTime createdAt;

  const Expense({
    required this.id,
    required this.budgetId,
    required this.amount,
    required this.category,
    required this.date,
    this.weekNumber,
    this.note,
    required this.createdAt,
  });

  @override
  List<Object?> get props =>
      [id, budgetId, amount, category, date, weekNumber, note, createdAt];

  /// Build an [Expense] from a backend DB row (snake_case keys).
  factory Expense.fromJson(Map<String, dynamic> json) {
    final categoryStr = (json['category'] as String).toLowerCase();
    final category = ExpenseCategory.values.firstWhere(
      (c) => c.name.toLowerCase() == categoryStr,
      orElse: () => ExpenseCategory.other,
    );
    return Expense(
      id: json['id'].toString(),
      budgetId: json['budget_id'].toString(),
      amount: double.parse(json['amount'].toString()),
      category: category,
      date: DateTime.parse(json['expense_date'] as String),
      weekNumber: json['week_number'] != null
          ? int.tryParse(json['week_number'].toString())
          : null,
      note: json['note'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'budgetId': budgetId,
        'amount': amount,
        'category': category.name,
        'note': note,
        'expense_date': date.toIso8601String().split('T').first,
        'week_number': weekNumber,
      };

  Expense copyWith({
    String? id,
    String? budgetId,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    int? weekNumber,
    String? note,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      budgetId: budgetId ?? this.budgetId,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      weekNumber: weekNumber ?? this.weekNumber,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// ============ Alert ============
enum AlertType { warning, danger, info }

class Alert extends Equatable {
  final String id;
  final String budgetId;
  final AlertType type;
  final String message;
  final DateTime triggeredAt;
  final bool isRead;

  const Alert({
    required this.id,
    required this.budgetId,
    required this.type,
    required this.message,
    required this.triggeredAt,
    this.isRead = false,
  });

  @override
  List<Object?> get props => [id, budgetId, type, message, triggeredAt, isRead];
}

// ============ Weekly Summary ============
class WeeklySummary extends Equatable {
  final int weekNumber;
  final double totalSpent;
  final double weeklyBudgetLimit;
  final Map<ExpenseCategory, double> spentByCategory;
  final DateTime weekStartDate;
  final DateTime weekEndDate;

  const WeeklySummary({
    required this.weekNumber,
    required this.totalSpent,
    required this.weeklyBudgetLimit,
    required this.spentByCategory,
    required this.weekStartDate,
    required this.weekEndDate,
  });

  double get remaining => weeklyBudgetLimit - totalSpent;
  double get percentageUsed =>
      (totalSpent / weeklyBudgetLimit * 100).clamp(0, 100);
  bool get isOverbudget => remaining < 0;

  @override
  List<Object?> get props => [
        weekNumber,
        totalSpent,
        weeklyBudgetLimit,
        spentByCategory,
        weekStartDate,
        weekEndDate,
      ];
}

// ============ Category Summary ============
class CategorySummary extends Equatable {
  final ExpenseCategory category;
  final double totalSpent;
  final double allocated;
  final double remaining;
  final DateTime period;

  const CategorySummary({
    required this.category,
    required this.totalSpent,
    required this.allocated,
    required this.remaining,
    required this.period,
  });

  double get percentageUsed => (totalSpent / allocated * 100).clamp(0, 100);

  @override
  List<Object?> get props =>
      [category, totalSpent, allocated, remaining, period];
}

// ============ Spending Status ============
enum SpendingStatus { safe, caution, danger }

extension SpendingStatusExt on SpendingStatus {
  String get label {
    switch (this) {
      case SpendingStatus.safe:
        return 'Safe Track';
      case SpendingStatus.caution:
        return 'Use Caution';
      case SpendingStatus.danger:
        return 'Overspending';
    }
  }

  String get emoji {
    switch (this) {
      case SpendingStatus.safe:
        return '●';
      case SpendingStatus.caution:
        return '⚠️';
      case SpendingStatus.danger:
        return '❌';
    }
  }
}

// ============ Emergency Withdrawal ============
enum WithdrawalReason {
  studentExpense('Unexpected student expense'),
  medicalEmergency('Medical emergency'),
  transportationEmergency('Transportation emergency'),
  other('Other');

  final String label;
  const WithdrawalReason(this.label);
}

class EmergencyWithdrawal extends Equatable {
  final String id;
  final String budgetId;
  final double amount;
  final WithdrawalReason reason;
  final String? notes;
  final DateTime withdrawnAt;
  final bool isApproved;
  final String? approvedBy;
  final DateTime createdAt;

  const EmergencyWithdrawal({
    required this.id,
    required this.budgetId,
    required this.amount,
    required this.reason,
    this.notes,
    required this.withdrawnAt,
    this.isApproved = true,
    this.approvedBy,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        budgetId,
        amount,
        reason,
        notes,
        withdrawnAt,
        isApproved,
        approvedBy,
        createdAt,
      ];

  factory EmergencyWithdrawal.fromJson(Map<String, dynamic> json) {
    final rawReason = (json['reason'] as String? ?? '').trim();
    final normalizedReason = rawReason.toLowerCase().replaceAll('_', '');
    final parsedReason = WithdrawalReason.values.firstWhere(
      (r) => r.name.toLowerCase() == normalizedReason,
      orElse: () => WithdrawalReason.other,
    );

    return EmergencyWithdrawal(
      id: json['id'].toString(),
      budgetId: json['budget_id'].toString(),
      amount: double.parse(json['amount'].toString()),
      reason: parsedReason,
      notes: json['notes'] as String?,
      withdrawnAt: DateTime.parse(json['withdrawn_at'] as String),
      isApproved: json['is_approved'] == true,
      approvedBy: json['approved_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'budgetId': budgetId,
        'amount': amount,
        'reason': reason.name,
        'notes': notes,
        'withdrawn_at': withdrawnAt.toIso8601String(),
        'is_approved': isApproved,
        'approved_by': approvedBy,
      };

  EmergencyWithdrawal copyWith({
    String? id,
    String? budgetId,
    double? amount,
    WithdrawalReason? reason,
    String? notes,
    DateTime? withdrawnAt,
    bool? isApproved,
    String? approvedBy,
    DateTime? createdAt,
  }) {
    return EmergencyWithdrawal(
      id: id ?? this.id,
      budgetId: budgetId ?? this.budgetId,
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
      notes: notes ?? this.notes,
      withdrawnAt: withdrawnAt ?? this.withdrawnAt,
      isApproved: isApproved ?? this.isApproved,
      approvedBy: approvedBy ?? this.approvedBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

// ============ Budget Carryover ============
class BudgetCarryover extends Equatable {
  final String id;
  final String previousBudgetId;
  final String currentBudgetId;
  final double savingsCarried;
  final double emergencyCarried;
  final DateTime rolledOverAt;

  const BudgetCarryover({
    required this.id,
    required this.previousBudgetId,
    required this.currentBudgetId,
    required this.savingsCarried,
    required this.emergencyCarried,
    required this.rolledOverAt,
  });

  @override
  List<Object?> get props => [
        id,
        previousBudgetId,
        currentBudgetId,
        savingsCarried,
        emergencyCarried,
        rolledOverAt,
      ];

  factory BudgetCarryover.fromJson(Map<String, dynamic> json) {
    return BudgetCarryover(
      id: json['id'].toString(),
      previousBudgetId: json['previous_budget_id'].toString(),
      currentBudgetId: json['current_budget_id'].toString(),
      savingsCarried: double.parse(json['savings_carried'].toString()),
      emergencyCarried: double.parse(json['emergency_carried'].toString()),
      rolledOverAt: DateTime.parse(json['rolled_over_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'previous_budget_id': previousBudgetId,
        'current_budget_id': currentBudgetId,
        'savings_carried': savingsCarried,
        'emergency_carried': emergencyCarried,
        'rolled_over_at': rolledOverAt.toIso8601String(),
      };
}
