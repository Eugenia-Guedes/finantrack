import '../models/auth_user.dart';

abstract class AuthRepository {
  AuthUser? get currentUser;

  bool get isAuthenticated;

  Stream<AuthUser?> get authStateChanges;

  Stream<void> get passwordRecoveryEvents;

  Future<AuthUser> signIn({required String email, required String password});

  Future<AuthUser?> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> sendPasswordResetEmail({
    required String email,
    String? redirectTo,
  });

  Future<void> updatePassword({required String newPassword});

  Future<void> resendConfirmationEmail({
    required String email,
    String? redirectTo,
  });
}
