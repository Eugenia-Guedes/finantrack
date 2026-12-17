import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../domain/models/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient _client;

  SupabaseAuthRepository(this._client);

  AuthUser _mapUser(User user) {
    final metadata = user.userMetadata;

    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      fullName: metadata?['full_name']?.toString() ?? '',
      avatarUrl: metadata?['avatar_url']?.toString(),
      isEmailVerified: user.emailConfirmedAt != null,
    );
  }

  @override
  AuthUser? get currentUser {
    final user = _client.auth.currentUser;

    return user == null ? null : _mapUser(user);
  }

  @override
  bool get isAuthenticated {
    return _client.auth.currentSession != null;
  }

  @override
  Stream<AuthUser?> get authStateChanges =>
      Stream<AuthUser?>.multi((controller) {
        final subscription = _client.auth.onAuthStateChange.listen(
          (state) {
            final user = state.session?.user;

            controller.add(user == null ? null : _mapUser(user));
          },
          onError: controller.addError,
          onDone: controller.close,
        );

        controller.onCancel = subscription.cancel;

        controller.add(isAuthenticated ? currentUser : null);
      });

  @override
  Stream<void> get passwordRecoveryEvents {
    return _client.auth.onAuthStateChange
        .where((state) => state.event == AuthChangeEvent.passwordRecovery)
        .map<void>((_) {});
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );

    final user = response.user;

    if (user == null || response.session == null) {
      throw StateError('Não foi possível iniciar a sessão.');
    }

    return _mapUser(user);
  }

  @override
  Future<AuthUser?> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signUp(
      email: email.trim().toLowerCase(),
      password: password,
      data: {'full_name': fullName.trim()},
    );

    final user = response.user;

    return user == null ? null : _mapUser(user);
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut(scope: SignOutScope.local);
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    String? redirectTo,
  }) async {
    await _client.auth.resetPasswordForEmail(
      email.trim().toLowerCase(),
      redirectTo: redirectTo,
    );
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  @override
  Future<void> resendConfirmationEmail({
    required String email,
    String? redirectTo,
  }) async {
    await _client.auth.resend(
      type: OtpType.signup,
      email: email.trim().toLowerCase(),
      emailRedirectTo: redirectTo,
    );
  }
}
