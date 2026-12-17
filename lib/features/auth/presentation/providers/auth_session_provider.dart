import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_provider.dart';

enum AuthSessionStatus {
  loading,
  unauthenticated,
  authenticated,
  passwordRecovery,
  error,
}

final passwordRecoveryModeProvider =
    NotifierProvider<PasswordRecoveryMode, bool>(PasswordRecoveryMode.new);

class PasswordRecoveryMode extends Notifier<bool> {
  @override
  bool build() => false;

  void activate() {
    state = true;
  }

  void deactivate() {
    state = false;
  }
}

final authSessionStatusProvider = Provider<AuthSessionStatus>((ref) {
  final authState = ref.watch(authStateProvider);
  final isRecovery = ref.watch(passwordRecoveryModeProvider);

  if (authState.isLoading) {
    return AuthSessionStatus.loading;
  }

  if (authState.hasError) {
    return AuthSessionStatus.error;
  }

  final user = authState.asData?.value;

  if (user == null) {
    return AuthSessionStatus.unauthenticated;
  }

  if (isRecovery) {
    return AuthSessionStatus.passwordRecovery;
  }

  return AuthSessionStatus.authenticated;
});
