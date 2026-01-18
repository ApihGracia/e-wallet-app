import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class UserProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _user;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load user data
  Future<void> loadUser() async {
    if (_authService.currentUser == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _user = await _authService.getUserData(_authService.currentUser!.uid);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Refresh user data
  Future<void> refreshUser() async {
    await loadUser();
  }

  // Clear user data
  void clearUser() {
    _user = null;
    _error = null;
    notifyListeners();
  }

  // Update balance locally
  void updateBalance(double newBalance) {
    if (_user != null) {
      _user = _user!.copyWith(balance: newBalance);
      notifyListeners();
    }
  }
}
