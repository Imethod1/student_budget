import 'package:dio/dio.dart';
import '../models/models.dart';
import 'api_client.dart';

class BudgetService {
  BudgetService._();
  static final BudgetService instance = BudgetService._();

  final _client = ApiClient.instance;

  /// Fetch the user's current active budget from the backend.
  /// Returns null if none exists yet.
  Future<Budget?> getCurrentBudget() async {
    try {
      final response = await _client.dio.get('/budgets/current');
      final data = response.data as Map<String, dynamic>;
      if (data['budget'] == null) return null;
      return Budget.fromJson(data['budget'] as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Create a new budget from the setup wizard inputs.
  Future<Budget> createBudget(BudgetSetupInputs inputs) async {
    final response = await _client.dio.post('/budgets', data: {
      'total_money': inputs.totalMoney,
      'duration_weeks': inputs.durationWeeks,
      'breakfast_cost': inputs.breakfastCost,
      'lunch_cost': inputs.lunchCost,
      'dinner_cost': inputs.dinnerCost,
      'transport_cost_per_trip': inputs.transportCostPerTrip,
      'transport_trips_per_day': inputs.tripsPerDay,
      'campus_days_per_week': inputs.campusDaysPerWeek,
      'academic_weekly_cost': inputs.academicWeeklyEstimate,
      'savings_fund': inputs.savingsFloor,
      'emergency_fund': inputs.emergencyFloor,
    });
    final data = response.data as Map<String, dynamic>;
    return Budget.fromJson(data['budget'] as Map<String, dynamic>);
  }

  /// Update an existing budget with partial fields.
  Future<Budget> updateBudget({
    required String budgetId,
    required Map<String, dynamic> updates,
  }) async {
    final response = await _client.dio.put('/budgets/$budgetId', data: updates);
    final data = response.data as Map<String, dynamic>;
    return Budget.fromJson(data['budget'] as Map<String, dynamic>);
  }

  /// Run a feasibility check without persisting a budget.
  Future<Map<String, dynamic>> feasibilityCheck(
      BudgetSetupInputs inputs) async {
    final response =
        await _client.dio.post('/budgets/feasibility-check', data: {
      'total_money': inputs.totalMoney,
      'duration_weeks': inputs.durationWeeks,
      'breakfast_cost': inputs.breakfastCost,
      'lunch_cost': inputs.lunchCost,
      'dinner_cost': inputs.dinnerCost,
      'transport_cost_per_trip': inputs.transportCostPerTrip,
      'transport_trips_per_day': inputs.tripsPerDay,
      'campus_days_per_week': inputs.campusDaysPerWeek,
      'academic_weekly_cost': inputs.academicWeeklyEstimate,
      'savings_fund': inputs.savingsFloor,
      'emergency_fund': inputs.emergencyFloor,
    });
    return response.data as Map<String, dynamic>;
  }
}
