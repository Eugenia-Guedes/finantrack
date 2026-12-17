import 'dart:async';

import 'package:finantrack/features/auth/domain/models/auth_user.dart';
import 'package:finantrack/features/auth/domain/repositories/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  final _authController = StreamController<AuthUser?>.broadcast();

  final _recoveryController = StreamController<void>.broadcast();

  AuthUser? _currentUser;

  bool shouldFail = false;
  bool passwordResetRequested = false;
  bool confirmationEmailRequested = false;
  bool passwordUpdated = false;

  Duration operationDelay = Duration.zero;

  static const testUser = AuthUser(
    id: 'test-user-001',
    email: 'teste@example.com',
    fullName: 'Usuário Teste',
    isEmailVerified: true,
  );

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  bool get isAuthenticated => _currentUser != null;

  @override
  Stream<AuthUser?> get authStateChanges =>
      Stream<AuthUser?>.multi((controller) {
        final subscription = _authController.stream.listen(
          controller.add,
          onError: controller.addError,
          onDone: controller.close,
        );

        controller.onCancel = subscription.cancel;

        controller.add(_currentUser);
      });

  @override
  Stream<void> get passwordRecoveryEvents => _recoveryController.stream;

  Future<void> _validateOperation() async {
    if (operationDelay != Duration.zero) {
      await Future<void>.delayed(operationDelay);
    }

    if (shouldFail) {
      throw Exception('Falha simulada');
    }
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    await _validateOperation();

    _currentUser = testUser;
    _authController.add(_currentUser);

    return testUser;
  }

  @override
  Future<AuthUser?> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await _validateOperation();

    return AuthUser(
      id: 'new-user-001',
      email: email,
      fullName: fullName,
      isEmailVerified: false,
    );
  }

  @override
  Future<void> signOut() async {
    await _validateOperation();

    _currentUser = null;
    _authController.add(null);
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    String? redirectTo,
  }) async {
    await _validateOperation();

    passwordResetRequested = true;
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    await _validateOperation();

    passwordUpdated = true;
  }

  @override
  Future<void> resendConfirmationEmail({
    required String email,
    String? redirectTo,
  }) async {
    await _validateOperation();

    confirmationEmailRequested = true;
  }

  void emitPasswordRecovery() {
    _recoveryController.add(null);
  }

  Future<void> dispose() async {
    await _authController.close();
    await _recoveryController.close();
  }
}
