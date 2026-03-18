import 'api_client.dart';

/// Service for admin-level operations and analytics.
class AdminService {
  static final AdminService instance = AdminService._internal();
  factory AdminService() => instance;
  AdminService._internal();

  final _client = ApiClient.instance.dio;

  int _toInt(dynamic value) => int.tryParse('${value ?? 0}') ?? 0;

  double _toDouble(dynamic value) => double.tryParse('${value ?? 0}') ?? 0;

  String _formatCategory(dynamic raw) {
    final value = (raw ?? '').toString().trim();
    if (value.isEmpty) return 'Unknown';
    return value[0].toUpperCase() + value.substring(1);
  }

  /// Get system statistics (total users, expenses, budgets)
  Future<Map<String, dynamic>> getSystemStats() async {
    final response = await _client.get('/admin/dashboard');
    final dashboard =
        Map<String, dynamic>.from(response.data['dashboard'] ?? const {});
    final users = Map<String, dynamic>.from(dashboard['users'] ?? const {});
    final budgets = Map<String, dynamic>.from(dashboard['budgets'] ?? const {});
    final expenses =
        Map<String, dynamic>.from(dashboard['expenses'] ?? const {});

    return {
      'totalUsers': _toInt(users['total_users']),
      'totalBudgets':
          _toInt(budgets['active_budgets'] ?? budgets['total_budgets']),
      'totalExpenses': _toInt(expenses['total_expenses']),
      'totalAmount': _toDouble(expenses['total_spent']),
    };
  }

  /// Get all users (admin only)
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final response =
        await _client.get('/admin/users', queryParameters: {'limit': 200});
    final users = response.data['users'];
    if (users is! List) return const [];

    return users.whereType<Map>().map((user) {
      final row = Map<String, dynamic>.from(user);
      return {
        'id': row['id'],
        'name': row['name'] ?? 'Unknown',
        'email': row['email'] ?? '',
        'expenseCount': _toInt(row['expense_count'] ?? row['expenseCount']),
        'totalSpent': _toDouble(row['total_spent'] ?? row['totalSpent']),
      };
    }).toList();
  }

  /// Get expense summary for all users
  Future<Map<String, dynamic>> getGlobalExpenseSummary() async {
    final dashboardResponse = await _client.get('/admin/dashboard');
    final metricsResponse = await _client.get('/admin/metrics');

    final dashboard = Map<String, dynamic>.from(
        dashboardResponse.data['dashboard'] ?? const {});
    final expenses =
        Map<String, dynamic>.from(dashboard['expenses'] ?? const {});
    final metrics =
        Map<String, dynamic>.from(metricsResponse.data['metrics'] ?? const {});

    final categoryBreakdown = (metrics['categoryBreakdown'] as List?)
            ?.whereType<Map>()
            .map((row) => Map<String, dynamic>.from(row))
            .toList() ??
        const <Map<String, dynamic>>[];

    final topCategory = categoryBreakdown.isEmpty
        ? 'Unknown'
        : _formatCategory(categoryBreakdown.first['category']);

    final totalSpent = _toDouble(expenses['total_spent']);

    return {
      'averageDailySpending': totalSpent / 30,
      'averageWeeklySpending': totalSpent / 4,
      'topCategory': topCategory,
    };
  }

  /// Get spending trends over time
  Future<List<Map<String, dynamic>>> getSpendingTrends({
    required String period, // 'week', 'month', 'semester'
  }) async {
    final response = await _client.get('/admin/metrics');
    final metrics =
        Map<String, dynamic>.from(response.data['metrics'] ?? const {});
    final rows = metrics['weeklySignups'];
    if (rows is! List) return const [];

    return rows
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  /// Get category breakdown across all users
  Future<Map<String, dynamic>> getCategoryBreakdown() async {
    final response = await _client.get('/admin/metrics');
    final metrics =
        Map<String, dynamic>.from(response.data['metrics'] ?? const {});
    final rows = (metrics['categoryBreakdown'] as List?)
            ?.whereType<Map>()
            .map((row) => Map<String, dynamic>.from(row))
            .toList() ??
        const <Map<String, dynamic>>[];
    return {'breakdown': rows};
  }
}
