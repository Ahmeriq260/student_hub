import 'package:flutter/foundation.dart';
import '../enums/app_enums.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

/// Controller that owns authentication state and business logic.
///
/// UI widgets observe this via ChangeNotifier and never talk to the service
/// directly — keeping a clean separation between presentation and logic.
class AuthController extends ChangeNotifier {
  AuthController(this._service);

  final AuthService _service;

  AuthState _state = AuthState.initial;
  User? _currentUser;
  String? _errorMessage;

  AuthState get state => _state;
  User? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == AuthState.loading;

  /// Attempt to register a new user. Returns true on success.
  Future<bool> register(User user) async {
    _setState(AuthState.loading);
    try {
      final ok = await _service.registerUser(user);
      if (!ok) {
        _errorMessage = 'An account with this email already exists';
        _setState(AuthState.error);
        return false;
      }
      _setState(AuthState.unauthenticated);
      return true;
    } catch (e) {
      _errorMessage = 'Registration failed. Please try again.';
      _setState(AuthState.error);
      return false;
    }
  }

  /// Attempt to log in. On success, persists remembered email if requested.
  Future<bool> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    _setState(AuthState.loading);
    try {
      final user = await _service.login(email, password);
      if (user == null) {
        _errorMessage = 'Invalid email or password';
        _setState(AuthState.error);
        return false;
      }

      _currentUser = user;
      await _service.setRememberedEmail(rememberMe ? email : null);
      _setState(AuthState.authenticated);
      return true;
    } catch (e) {
      _errorMessage = 'Login failed. Please try again.';
      _setState(AuthState.error);
      return false;
    }
  }

  Future<String?> getRememberedEmail() => _service.getRememberedEmail();

  Future<void> logout() async {
    _currentUser = null;
    _setState(AuthState.unauthenticated);
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }
}
