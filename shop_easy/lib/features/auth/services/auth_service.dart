import 'package:dio/dio.dart';
import 'package:shop_easy/core/network/api_client.dart';
import 'package:shop_easy/features/auth/models/user_model.dart';

class AuthService {
  final Dio _dio;

  AuthService({Dio? dio}) : _dio = dio ?? ApiClient.dio;

  /// Đăng nhập: POST /auth/login
  /// Nhận accessToken và gắn vào header Authorization của ApiClient
  Future<User> login(String username, String password) async {
    final response = await _dio.post(
      '/auth/login',
      data: {
        'username': username,
        'password': password,
        'expiresInMins': 43200,
      },
    );
    final data = response.data as Map<String, dynamic>;
    final token = data['accessToken'] as String?;
    if (token != null && token.isNotEmpty) {
      ApiClient.setAuthToken(token);
      return getMe();
    }
    return User.fromJson(data);
  }

  /// Lấy thông tin người dùng hiện tại: GET /auth/me
  Future<User> getMe() async {
    final response = await _dio.get('/auth/me');
    return User.fromJson(response.data as Map<String, dynamic>);
  }

  /// Đăng xuất: xóa token khỏi header
  void logout() {
    ApiClient.clearAuthToken();
  }
}
