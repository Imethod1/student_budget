import '../models/models.dart';
import 'api_client.dart';

class ExpenseService {
  ExpenseService._();
  static final ExpenseService instance = ExpenseService._();

  final _client = ApiClient.instance;

  /// Add a new expense.
  Future<Expense> addExpense({
    required String budgetId,
    required double amount,
    required ExpenseCategory category,
    String? note,
    DateTime? date,
  }) async {
    final expenseDate = date ?? DateTime.now();
    final response = await _client.dio.post('/expenses', data: {
      'budgetId': budgetId,
      'amount': amount,
      'category': category.name,
      'note': note,
      'expense_date': expenseDate.toIso8601String().split('T').first,
      'expense_time':
          '${expenseDate.hour.toString().padLeft(2, '0')}:${expenseDate.minute.toString().padLeft(2, '0')}:00',
    });
    final data = response.data as Map<String, dynamic>;
    return Expense.fromJson(data['expense'] as Map<String, dynamic>);
  }

  /// Fetch expenses, optionally filtered by budgetId, category, date range.
  Future<List<Expense>> getExpenses({
    String? budgetId,
    String? category,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int limit = 100,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (budgetId != null) queryParams['budgetId'] = budgetId;
    if (category != null) queryParams['category'] = category;
    if (startDate != null) {
      queryParams['startDate'] = startDate.toIso8601String().split('T').first;
    }
    if (endDate != null) {
      queryParams['endDate'] = endDate.toIso8601String().split('T').first;
    }

    final response = await _client.dio.get(
      '/expenses',
      queryParameters: queryParams,
    );
    final data = response.data as Map<String, dynamic>;
    final list = data['expenses'] as List<dynamic>;
    return list
        .map((e) => Expense.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Delete an expense by ID.
  Future<void> deleteExpense(String expenseId) async {
    await _client.dio.delete('/expenses/$expenseId');
  }

  /// Weekly summary for a given budget.
  Future<Map<String, dynamic>> getWeeklySummary({
    required String budgetId,
    int? weekNumber,
  }) async {
    final params = <String, dynamic>{'budgetId': budgetId};
    if (weekNumber != null) params['weekNumber'] = weekNumber;
    final response = await _client.dio.get(
      '/expenses/summary/weekly',
      queryParameters: params,
    );
    return response.data as Map<String, dynamic>;
  }

  /// Category spending summary for a given budget.
  Future<Map<String, dynamic>> getCategorySummary({
    required String budgetId,
  }) async {
    final response = await _client.dio.get(
      '/expenses/summary/by-category',
      queryParameters: {'budgetId': budgetId},
    );
    return response.data as Map<String, dynamic>;
  }
}
