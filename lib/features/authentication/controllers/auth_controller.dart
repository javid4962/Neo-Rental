import 'package:flutter/material.dart';
import '../../../database/database_service.dart';
import '../../../models/user.dart';

class AuthController extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;
  User? _currentUser;
  bool _isLoading = false;

  AuthController() {
    loadSession();
  }

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;

  void loadSession() {
    final activeEmail = _db.getActiveUserEmail();
    if (activeEmail != null) {
      _currentUser = _db.getUser(activeEmail);
      notifyListeners();
    }
  }

  Future<String?> login(String email, String password, bool rememberMe) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulate minimal network latency for realistic UX shimmer/loading
      await Future.delayed(const Duration(milliseconds: 600));

      final user = _db.getUser(email);
      if (user == null || user.password != password) {
        _isLoading = false;
        notifyListeners();
        return 'Invalid email or password';
      }

      _currentUser = user;
      if (rememberMe) {
        await _db.setActiveUserEmail(email);
      } else {
        await _db.setActiveUserEmail(null);
      }

      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return 'An error occurred: $e';
    }
  }

  Future<String?> signup({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 600));

      final existingUser = _db.getUser(email);
      if (existingUser != null) {
        _isLoading = false;
        notifyListeners();
        return 'An account with this email already exists';
      }

      final newUser = User(
        fullName: name,
        email: email,
        password: password,
        phoneNumber: phone,
        createdAt: DateTime.now(),
      );

      await _db.saveUser(newUser);
      _currentUser = newUser;
      await _db.setActiveUserEmail(email);

      _isLoading = false;
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return 'An error occurred: $e';
    }
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    String? profileImage,
    String? drivingLicense,
  }) async {
    if (_currentUser == null) return;

    final updatedUser = _currentUser!.copyWith(
      fullName: name,
      phoneNumber: phone,
      profileImage: profileImage,
      drivingLicense: drivingLicense,
    );

    await _db.saveUser(updatedUser);
    _currentUser = updatedUser;
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    await _db.setActiveUserEmail(null);
    notifyListeners();
  }
}
