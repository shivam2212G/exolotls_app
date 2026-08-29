import 'package:flutter/material.dart';
import 'api_service.dart';

class TransactionProvider with ChangeNotifier {
  Map<String, dynamic>? _dashboardData;
  List<dynamic> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, dynamic>? get dashboardData => _dashboardData;
  List<dynamic> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchDashboard(String token) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _dashboardData = await ApiService.getDashboardData(token);
    } catch (e) {
      _errorMessage = 'Failed to load dashboard data';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTransactions(String token) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.getTransactions(token);
      _transactions = response['data'] ?? [];
    } catch (e) {
      _errorMessage = 'Failed to load transactions';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> addTransaction(String token, Map<String, dynamic> data) async {
    try {
      final response = await ApiService.createTransaction(token, data);
      if (response.containsKey('data')) {
        await fetchDashboard(token);
        await fetchTransactions(token);
        return {'success': true};
      } else {
        // Extract validation errors if any
        String msg = response['message'] ?? 'Failed to add transaction';
        if (response['errors'] != null) {
          var errors = response['errors'] as Map<String, dynamic>;
          msg = errors.values.first[0].toString();
        }
        return {'success': false, 'message': msg};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error while saving'};
    }
  }

  Future<bool> deleteTransaction(String token, int id) async {
    try {
      await ApiService.deleteTransaction(token, id);
      await fetchDashboard(token);
      await fetchTransactions(token);
      return true;
    } catch (e) {
      return false;
    }
  }
}
