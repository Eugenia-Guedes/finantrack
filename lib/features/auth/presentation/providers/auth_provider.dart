import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/supabase_service.dart';
import '../../data/repositories/auth_error_mapper.dart';
import '../../data/repositories/supabase_auth_repository.dart';
import '../../domain/models/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository(SupabaseService.client);
});

final authStateProvider = StreamProvider<AuthUser?>((ref) {
  final repository = ref.watch(authRepositoryProvider);

  return repository.authStateChanges;
});

final currentUserProvider = Provider<AuthUser?>((ref) {
  final authState = ref.watch(authStateProvider);

  return authState.asData?.value;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);

  return user != null;
});

final passwordRecoveryProvider = StreamProvider<void>((ref) {
  final repository = ref.watch(authRepositoryProvider);

  return repository.passwordRecoveryEvents;
});

final authControllerProvider =
    NotifierProvider<AuthController, AsyncValue<void>>(AuthController.new);

class AuthController extends Notifier<AsyncValue<void>> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  AsyncValue<void> build() {
    return const AsyncData(null);
  }

  Future<bool> signIn({required String email, required String password}) async {
    return _execute(() async {
      await _repository.signIn(email: email, password: password);
    });
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    return _execute(() async {
      await _repository.signUp(
        fullName: fullName,
        email: email,
        password: password,
      );
    });
  }

  Future<bool> signOut() async {
    return _execute(() async {
      await _repository.signOut();
    });
  }

  Future<bool> sendPasswordResetEmail({
    required String email,
    String? redirectTo,
  }) async {
    return _execute(() async {
      await _repository.sendPasswordResetEmail(
        email: email,
        redirectTo: redirectTo,
      );
    });
  }

  Future<bool> updatePassword({required String newPassword}) async {
    return _execute(() async {
      await _repository.updatePassword(newPassword: newPassword);
    });
  }

  Future<bool> resendConfirmationEmail({
    required String email,
    String? redirectTo,
  }) async {
    return _execute(() async {
      await _repository.resendConfirmationEmail(
        email: email,
        redirectTo: redirectTo,
      );
    });
  }

  void clearError() {
    if (!state.isLoading) {
      state = const AsyncData(null);
    }
  }

  Future<bool> _execute(Future<void> Function() operation) async {
    if (state.isLoading) {
      return false;
    }

    state = const AsyncLoading();

    try {
      await operation();

      state = const AsyncData(null);

      return true;
    } catch (error, stackTrace) {
      state = AsyncError(AuthErrorMapper.map(error), stackTrace);

      return false;
    }
  }
}
