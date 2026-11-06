import 'dart:convert';

import 'package:mobile/core/local/user_storage.dart';
import 'package:mobile/features/auth/domain/entities/login_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsUserStorage implements UserStorage {
  static const _userKey = 'current_user';

  const SharedPrefsUserStorage();

  @override
  Future<void> saveUser(LoginUserEntity user) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode({
      'id': user.id,
      'name': user.name,
      'email': user.email,
      'role': user.role,
    });
    await prefs.setString(_userKey, json);
  }

  @override
  Future<LoginUserEntity?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_userKey);
    if (json == null) return null;

    final map = jsonDecode(json) as Map<String, dynamic>;
    return LoginUserEntity(
      id: map['id'] as int,
      name: map['name'] as String,
      email: map['email'] as String,
      role: map['role'] as String,
    );
  }

  @override
  Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }
}
