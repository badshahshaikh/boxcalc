
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/enums.dart';
import '../../domain/repositories/auth_repo.dart';

class AuthLocalRepo implements AuthRepo {
  static const _key = 'boxtrack.session.v1';
  AuthSession? _session;

  @override
  Future<AuthSession?> currentSession() async {
    if (_session != null) return _session;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _session = AuthSession(
        userId: json['userId'] as String? ?? 'local-user',
        role: UserRole.values.firstWhere((r) => r.name == json['role'], orElse: () => UserRole.customer),
        customerId: json['customerId'] as String?,
      );
      return _session;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AuthSession> signInAsRole(UserRole role, {String? customerId, String? userId}) async {
    final session = AuthSession(userId: userId ?? 'local-${role.name}', role: role, customerId: customerId);
    _session = session;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode({'userId': session.userId, 'role': session.role.name, 'customerId': session.customerId}));
    return session;
  }

  @override
  Future<void> signOut() async {
    _session = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
