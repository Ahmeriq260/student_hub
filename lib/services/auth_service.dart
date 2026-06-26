import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

/// Persists registered users and remembered sessions using SharedPreferences.
class AuthService {
  static const _kUsersKey = 'registered_users';
  static const _kRememberedEmailKey = 'remembered_email';

  Future<bool> registerUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _getAllUsers();

    final emailExists = users.any(
      (u) => u.email.toLowerCase() == user.email.toLowerCase(),
    );
    if (emailExists) return false;

    users.add(user);
    final encoded = users.map((u) => jsonEncode(u.toJson())).toList();
    await prefs.setStringList(_kUsersKey, encoded);
    return true;
  }

  Future<User?> login(String email, String password) async {
    final users = await _getAllUsers();
    try {
      return users.firstWhere(
        (u) =>
            u.email.toLowerCase() == email.toLowerCase() &&
            u.password == password,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> setRememberedEmail(String? email) async {
    final prefs = await SharedPreferences.getInstance();
    if (email == null || email.isEmpty) {
      await prefs.remove(_kRememberedEmailKey);
    } else {
      await prefs.setString(_kRememberedEmailKey, email);
    }
  }

  Future<String?> getRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kRememberedEmailKey);
  }

  Future<List<User>> _getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kUsersKey) ?? <String>[];
    return list
        .map((s) => User.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }
}
