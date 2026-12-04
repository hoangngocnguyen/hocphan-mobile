import 'package:dio/dio.dart';

class ApiClient {
  ApiClient._();

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  static void setAuthToken(String token) {
    dio.options.headers['Authorization'] = 'Bearer $token';
  }

  static String? getAuthToken() {
    final authorization = dio.options.headers['Authorization'];
    if (authorization is! String) return null;

    const prefix = 'Bearer ';
    if (!authorization.startsWith(prefix)) return null;
    final token = authorization.substring(prefix.length).trim();
    return token.isEmpty ? null : token;
  }

  static void clearAuthToken() {
    dio.options.headers.remove('Authorization');
  }
}
