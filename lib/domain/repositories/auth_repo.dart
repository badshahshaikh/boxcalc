
import '../models/enums.dart';

class AuthSession {
  final String userId;
  final UserRole role;
  final String? customerId;
  const AuthSession({required this.userId, required this.role, this.customerId});
}

abstract class AuthRepo {
  Future<AuthSession?> currentSession();
  Future<AuthSession> signInAsRole(UserRole role, {String? customerId, String? userId});
  Future<void> signOut();
}
