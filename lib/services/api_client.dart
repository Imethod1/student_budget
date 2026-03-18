import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Base URL of the Node.js backend.
/// Override with:
///   flutter run --dart-define=API_BASE_URL=http://127.0.0.1:3001/api
///
/// Defaults:
/// - Android emulator   -> http://10.0.2.2:3001/api
/// - Web/desktop        -> http://127.0.0.1:3001/api
/// - Physical device    -> use --dart-define or adb reverse + 127.0.0.1
const String _kApiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

String get kApiBaseUrl {
  if (_kApiBaseUrlOverride.isNotEmpty) {
    return _kApiBaseUrlOverride;
  }

  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:3001/api';
  }

  return 'http://127.0.0.1:3001/api';
}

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
