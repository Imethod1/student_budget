import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Base URL of the Node.js backend.
/// - Android emulator   → http://10.0.2.2:3001/api
/// - iOS simulator/web  → http://localhost:3001/api
/// - Physical device    → http://<your-local-ip>:3001/api
const String kApiBaseUrl = 'http://10.0.2.2:3001/api';

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  final _storage = const FlutterSecureStorage();
  late final Dio dio;

  /// Call once in main() before runApp().
  void init() {
    dio = Dio(
      BaseOptions(
        baseUrl: kApiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    // Attach JWT automatically to every request.
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (DioException err, handler) {
          // Let callers handle specific HTTP errors.
          handler.next(err);
        },
      ),
    );
  }

  Future<void> saveToken(String token) =>
      _storage.write(key: 'auth_token', value: token);

  Future<String?> getToken() => _storage.read(key: 'auth_token');

  Future<void> clearToken() => _storage.delete(key: 'auth_token');
}
