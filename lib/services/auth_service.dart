import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../models/user.dart';

class AuthService extends ChangeNotifier {
  final Box<User> userBox;
  final Box _prefsBox;
  User? _currentUser;
  static const String _currentUserIdKey = 'current_user_id';

  AuthService(this.userBox, this._prefsBox) {
    _loadCurrentUser();
  }

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  void _loadCurrentUser() {
    final userId = _prefsBox.get(_currentUserIdKey);
    if (userId != null && userId is String) {
      _currentUser = userBox.get(userId);
      if (_currentUser != null) {
        debugPrint('Restored login session for: ${_currentUser!.email}');
      }
    }
  }

  Future<void> _saveCurrentUserId(String userId) async {
    await _prefsBox.put(_currentUserIdKey, userId);
  }

  Future<void> _clearCurrentUserId() async {
    await _prefsBox.delete(_currentUserIdKey);
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<String?> signUp({
    required String email,
    required String name,
    required String password,
  }) async {
    try {
      if (!_isValidEmail(email)) {
        return 'Please enter a valid email address';
      }

      final existingUser = userBox.values.firstWhere(
        (user) => user.email.toLowerCase() == email.toLowerCase(),
        orElse: () => User(
          id: '',
          email: '',
          name: '',
          passwordHash: '',
          createdAt: DateTime.now(),
        ),
      );

      if (existingUser.id.isNotEmpty) {
        return 'An account with this email already exists';
      }

      final passwordError = _validatePassword(password);
      if (passwordError != null) {
        return passwordError;
      }

      final user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        email: email.toLowerCase().trim(),
        name: name.trim(),
        passwordHash: _hashPassword(password),
        createdAt: DateTime.now(),
      );

      await userBox.put(user.id, user);
      _currentUser = user;
      await _saveCurrentUserId(user.id);
      notifyListeners();

      return null;
    } catch (e) {
      debugPrint('Error during sign up: $e');
      return 'Failed to create account. Please try again.';
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = userBox.values.firstWhere(
        (user) => user.email.toLowerCase() == email.toLowerCase(),
        orElse: () => User(
          id: '',
          email: '',
          name: '',
          passwordHash: '',
          createdAt: DateTime.now(),
        ),
      );

      if (user.id.isEmpty) {
        return 'No account found with this email';
      }

      if (user.passwordHash != _hashPassword(password)) {
        return 'Incorrect password';
      }

      _currentUser = user;
      await _saveCurrentUserId(user.id);
      notifyListeners();

      return null;
    } catch (e) {
      debugPrint('Error during login: $e');
      return 'Failed to login. Please try again.';
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    await _clearCurrentUserId();
    notifyListeners();
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  String? _validatePassword(String password) {
    if (password.length < 6) {
      return 'Password must be at least 6 characters long';
    }
    return null;
  }
}
