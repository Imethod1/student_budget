import 'package:dio/dio.dart';
import '../models/models.dart';
import 'api_client.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _client = ApiClient.instance;

  /// Register a new user. Stores the JWT on success.
  Future<({String token, User user})> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final response = await _client.dio.post('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
      'confirmPassword': confirmPassword,
    });
    final data = response.data as Map<String, dynamic>;
    await _client.saveToken(data['token'] as String);
    return (
      token: data['token'] as String,
      user: User.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  /// Login an existing user. Stores the JWT on success.
  Future<({String token, User user})> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    final data = response.data as Map<String, dynamic>;
    await _client.saveToken(data['token'] as String);
    return (
      token: data['token'] as String,
      user: User.fromJson(data['user'] as Map<String, dynamic>),
    );
  }

  /// Restore session from stored token. Returns null if token is missing or invalid.
  Future<User?> restoreSession() async {
    final token = await _client.getToken();
    if (token == null) return null;
    try {
      final response = await _client.dio.get('/auth/me');
      final data = response.data as Map<String, dynamic>;
      return User.fromJson(data['user'] as Map<String, dynamic>);
    } on DioException {
      await _client.clearToken();
      return null;
    }
  }

  /// Logout: calls backend then clears stored token.
  Future<void> logout() async {
    try {
      await _client.dio.post('/auth/logout');
    } on DioException {
      // Ignore network errors during logout.
    } finally {
      await _client.clearToken();
    }
  }

  /// Request a password reset email/token.
  /// In development, backend may return a resetToken for local testing.
  Future<({String message, String? resetToken})> forgotPassword({
    required String email,
  }) async {
    final response = await _client.dio.post('/auth/forgot-password', data: {
      'email': email,
    });
    final data = response.data as Map<String, dynamic>;
    return (
      message: (data['message'] as String?) ??
          'If an account with that email exists, a reset link has been sent.',
      resetToken: data['resetToken'] as String?,
    );
  }

  /// Reset password using reset token.
  Future<String> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    final response = await _client.dio.post('/auth/reset-password', data: {
      'token': token,
      'newPassword': newPassword,
    });
    final data = response.data as Map<String, dynamic>;
    return (data['message'] as String?) ??
        'Password reset successfully. You can now log in.';
  }
}
