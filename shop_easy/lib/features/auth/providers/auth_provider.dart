import 'package:flutter/foundation.dart';
import 'package:shop_easy/core/network/api_error.dart';
import 'package:shop_easy/features/auth/models/user_model.dart';
import 'package:shop_easy/features/auth/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service;

  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  AuthProvider({AuthService? service}) : _service = service ?? AuthService();

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _service.login(username.trim(), password);
    } catch (e) {
      _error = errorMessage(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return _user != null;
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

  void logout() {
    _service.logout();
    _user = null;
    _error = null;
    notifyListeners();
  }
}
