import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_easy/core/network/api_client.dart';
import 'package:shop_easy/core/network/api_error.dart';
import 'package:shop_easy/features/auth/models/user_model.dart';
import 'package:shop_easy/features/auth/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  static const _rememberLoginKey = 'remember_login';
  static const _savedUsernameKey = 'saved_username';
  static const _authTokenKey = 'auth_access_token';

  final AuthService _service;
  final SharedPreferences? _preferences;

  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  bool get isRememberLoginEnabled =>
      _preferences?.getBool(_rememberLoginKey) ?? false;

  String get savedUsername =>
      _preferences?.getString(_savedUsernameKey) ?? '';

  AuthProvider({AuthService? service, SharedPreferences? preferences})
      : _service = service ?? AuthService(),
        _preferences = preferences;

  Future<bool> login(
    String username,
    String password, {
    bool rememberLogin = false,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _service.login(username.trim(), password);

      if (_user != null) {
        final prefs = _preferences ?? await SharedPreferences.getInstance();
        await prefs.setBool(_rememberLoginKey, rememberLogin);

        if (rememberLogin) {
          await prefs.setString(_savedUsernameKey, username.trim());
          final token = ApiClient.getAuthToken();
          if (token != null) {
            await prefs.setString(_authTokenKey, token);
          }
        } else {
          await prefs.remove(_authTokenKey);
          await prefs.remove(_savedUsernameKey);
        }
      }
    } catch (e) {
      _error = errorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return _user != null;
  }

  Future<bool> restoreSession() async {
    final prefs = _preferences ?? await SharedPreferences.getInstance();

    if (prefs.getBool(_rememberLoginKey) != true) {
      ApiClient.clearAuthToken();
      _user = null;
      notifyListeners();
      return false;
    }

    final token = prefs.getString(_authTokenKey);
    if (token == null || token.isEmpty) {
      _user = null;
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      ApiClient.setAuthToken(token);
      _user = await _service.getMe();
      return true;
    } catch (e) {
      await prefs.remove(_authTokenKey);
      await prefs.remove(_savedUsernameKey);
      await prefs.setBool(_rememberLoginKey, false);
      ApiClient.clearAuthToken();
      _user = null;
      _error = errorMessage(e);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshProfile() async {
    try {
      _user = await _service.getMe();
      notifyListeners();
    } catch (e) {
      _error = errorMessage(e);
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _service.logout();
    final prefs = _preferences ?? await SharedPreferences.getInstance();
    await prefs.remove(_authTokenKey);
    await prefs.remove(_savedUsernameKey);
    await prefs.setBool(_rememberLoginKey, false);
    _user = null;
    _error = null;
    notifyListeners();
  }

  Future<void> setRememberLoginEnabled(bool value) async {
    final prefs = _preferences ?? await SharedPreferences.getInstance();
    await prefs.setBool(_rememberLoginKey, value);

    if (value) {
      final username = _user?.username;
      if (username != null && username.isNotEmpty) {
        await prefs.setString(_savedUsernameKey, username);
      }

      final token = ApiClient.getAuthToken();
      if (token != null) {
        await prefs.setString(_authTokenKey, token);
      }
    } else {
      await prefs.remove(_authTokenKey);
      await prefs.remove(_savedUsernameKey);
    }

    notifyListeners(); // báo các widget đang listen qua watch với AuthProvider để rebuild UI khi thay đổi giá trị.
  }
}
