import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = true;
  String? _token;
  final ApiService _apiService = ApiService();

  UserModel? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  bool get isProfesor => _user?.isProfesor ?? false;
  bool get isAlumno => _user?.isAlumno ?? false;
  String? get token => _token;

  AuthProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    _isLoading = true;
    notifyListeners();
    
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userData = prefs.getString('user');
    
    if (token != null && userData != null) {
      _token = token;
      _user = UserModel.fromJson(jsonDecode(userData));
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final result = await _apiService.login(email, password);
    
    if (result['success']) {
      _user = result['user'];
      _token = result['token'];
      _isLoading = false;
      notifyListeners();
      return true;
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    _isLoading = true;
    notifyListeners();

    final result = await _apiService.register(
      name: name,
      email: email,
      password: password,
      role: role,
    );
    
    if (result['success']) {
      _user = result['user'];
      _token = result['token'];
      _isLoading = false;
      notifyListeners();
      return true;
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }

  void logout() async {
    await _apiService.logout();
    _user = null;
    _token = null;
    notifyListeners();
  }
}