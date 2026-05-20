import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _username;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get username => _username;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => apiService.isAuthenticated;

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    await apiService.loadToken();
    if (apiService.isAuthenticated) {
      final prefs = await SharedPreferences.getInstance();
      _username = prefs.getString('username');
    }
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await apiService.login(username, password);
    _isLoading = false;

    if (result['success']) {
      final data = result['data'];
      await apiService.setToken(data['token']);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', data['username']);
      _username = data['username'];
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await apiService.register(username, password);
    _isLoading = false;

    if (result['success']) {
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await apiService.clearToken();
    _username = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
