import 'api_client.dart';

/// Service for admin-level operations and analytics.
class AdminService {
  static final AdminService instance = AdminService._internal();
  factory AdminService() => instance;
  AdminService._internal();

  final _client = ApiClient.instance.dio;

  /// Get system statistics (total users, expenses, budgets)
  Future<Map<String, dynamic>> getSystemStats() async {
    final response = await _client.get('/admin/stats');
    return response.data;
  }

  /// Get all users (admin only)
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final response = await _client.get('/admin/users');
    return List<Map<String, dynamic>>.from(response.data['users'] ?? []);
  }

  /// Get expense summary for all users
  Future<Map<String, dynamic>> getGlobalExpenseSummary() async {
    final response = await _client.get('/admin/expenses/summary');
    return response.data;
  }

  /// Get spending trends over time
  Future<List<Map<String, dynamic>>> getSpendingTrends({
    required String period, // 'week', 'month', 'semester'
  }) async {
    final response = await _client.get(
      '/admin/trends',
      queryParameters: {'period': period},
    );
    return List<Map<String, dynamic>>.from(response.data['trends'] ?? []);
  }

  /// Get category breakdown across all users
  Future<Map<String, dynamic>> getCategoryBreakdown() async {
    final response = await _client.get('/admin/categories/breakdown');
    return response.data;
  }
}
