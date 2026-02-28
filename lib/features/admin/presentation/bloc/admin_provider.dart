import 'package:flutter/foundation.dart';
import '../../../../shared/models/user_model.dart';
import '../../../../shared/services/api_service.dart';

class AdminProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<UserModel> _users = [];
  Map<String, dynamic> _analytics = {};
  bool _isLoading = false;
  String? _error;

  List<UserModel> get users => _users;
  Map<String, dynamic> get analytics => _analytics;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<UserModel> get customers =>
      _users.where((u) => u.role.name == 'customer').toList();

  List<UserModel> get manufacturers =>
      _users.where((u) => u.role.name == 'manufacturer').toList();

  Future<void> loadUsers() async {
    _isLoading = true;
    notifyListeners();

    try {
      _users = await _apiService.getAllUsers();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAnalytics() async {
    _isLoading = true;
    notifyListeners();

    try {
      _analytics = await _apiService.getAnalytics();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleUserStatus(String userId, bool isActive) async {
    try {
      await _apiService.toggleUserStatus(userId, isActive);
      final index = _users.indexWhere((u) => u.id == userId);
      if (index != -1) {
        _users[index] = _users[index].copyWith(isActive: isActive);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
