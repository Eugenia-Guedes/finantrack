import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/app.dart';
import 'package:finantrack/core/router/app_router.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_session_provider.dart';

import 'fakes/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeAuthRepository();

    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
  });

  tearDown(() async {
    container.dispose();
    await repository.dispose();
  });

  Future<void> openApp(WidgetTester tester) async {
    await repository.signIn(email: 'teste@example.com', password: 'Senha@123');

    await tester.binding.setSurfaceSize(const Size(1280, 1000));

    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FinanTrackApp(),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> openRecovery(WidgetTester tester) async {
    await openApp(tester);

    repository.emitPasswordRecovery();

    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String label) async {
    final finder = find.text(label).last;

    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fillPasswords(
    WidgetTester tester, {
    String password = 'NovaSenha@123',
    String confirmation = 'NovaSenha@123',
  }) async {
    final fields = find.byType(TextFormField);

    await tester.enterText(fields.at(0), password);
    await tester.enterText(fields.at(1), confirmation);
  }

  group('Recuperação e redefinição de senha', () {
    testWidgets('Evento de recuperação abre redefinição', (tester) async {
      await openRecovery(tester);

      expect(
        container.read(authSessionStatusProvider),
        AuthSessionStatus.passwordRecovery,
      );

      expect(find.text('Crie uma nova senha'), findsOneWidget);
    });

    testWidgets('Bloqueia dashboard durante recuperação', (tester) async {
      await openRecovery(tester);

      container.read(appRouterProvider).go('/');

      await tester.pumpAndSettle();

      expect(find.text('Crie uma nova senha'), findsOneWidget);

      expect(find.text('Visão geral'), findsNothing);
    });

    testWidgets('Exibe os dois campos de senha', (tester) async {
      await openRecovery(tester);

      expect(find.byType(TextFormField), findsNWidgets(2));
    });

    testWidgets('Valida campos obrigatórios', (tester) async {
      await openRecovery(tester);

      await tapText(tester, 'Redefinir senha');

      expect(find.text('Informe uma senha.'), findsOneWidget);

      expect(find.text('Confirme sua senha.'), findsOneWidget);

      expect(repository.passwordUpdated, isFalse);
    });

    testWidgets('Rejeita senhas diferentes', (tester) async {
      await openRecovery(tester);

      await fillPasswords(tester, confirmation: 'OutraSenha@123');

      await tapText(tester, 'Redefinir senha');

      expect(find.text('As senhas não coincidem.'), findsOneWidget);

      expect(repository.passwordUpdated, isFalse);
    });

    testWidgets('Redefine senha com sucesso', (tester) async {
      await openRecovery(tester);

      await fillPasswords(tester);

      await tapText(tester, 'Redefinir senha');

      expect(repository.passwordUpdated, isTrue);

      expect(find.text('Senha redefinida!'), findsOneWidget);
    });

    testWidgets('Retorna ao login após redefinir senha', (tester) async {
      await openRecovery(tester);

      await fillPasswords(tester);

      await tapText(tester, 'Redefinir senha');

      await tapText(tester, 'Ir para o login');

      expect(repository.isAuthenticated, isFalse);

      expect(container.read(passwordRecoveryModeProvider), isFalse);

      expect(find.text('Bem-vindo de volta!'), findsOneWidget);
    });
  });
}
