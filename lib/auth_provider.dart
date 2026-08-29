import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  Map<String, dynamic>? _user;
  bool _isLoading = false;

  String? get token => _token;
  Map<String, dynamic>? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    final userStr = prefs.getString('user');
    if (userStr != null) {
      _user = jsonDecode(userStr);
    }
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.login(email, password);
      if (response.containsKey('token')) {
        _token = response['token'];
        _user = response['user'];
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', _token!);
        await prefs.setString('user', jsonEncode(_user));
        
        _isLoading = false;
        notifyListeners();
        return {'success': true};
      } else {
        _isLoading = false;
        notifyListeners();
        return {'success': false, 'message': response['message'] ?? 'Invalid credentials'};
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'message': 'Network error. Please check your connection.'};
    }
  }

  Future<Map<String, dynamic>> register(String name, String email, String password, String confirm) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.register(name, email, password, confirm);
      _isLoading = false;
      notifyListeners();
      
      if (response.containsKey('token') || response.containsKey('user')) {
        return {'success': true};
      } else {
        String msg = response['message'] ?? 'Registration failed';
        if (response['errors'] != null) {
          var errors = response['errors'] as Map<String, dynamic>;
          msg = errors.values.first[0].toString();
        }
        return {'success': false, 'message': msg};
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'message': 'Network error'};
    }
  }

  Future<void> logout() async {
    if (_token != null) {
      await ApiService.logout(_token!);
    }
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');
    notifyListeners();
  }
}
