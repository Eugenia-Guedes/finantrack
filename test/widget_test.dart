import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/app.dart';
import 'package:finantrack/core/router/app_router.dart';
import 'package:finantrack/core/theme/theme_provider.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_session_provider.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_provider.dart';
import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';

import 'features/auth/fakes/fake_auth_repository.dart';

Future<ProviderContainer> loadApp(
  WidgetTester tester, {
  bool authenticated = true,
}) async {
  final repository = FakeAuthRepository();

  if (authenticated) {
    await repository.signIn(email: 'teste@example.com', password: 'Senha@123');
  }

  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
      transactionsProvider.overrideWith((ref) async => []),
      categoriesProvider.overrideWith((ref) async => []),
    ],
  );

  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    await repository.dispose();
  });

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const FinanTrackApp(),
    ),
  );

  await tester.pumpAndSettle();

  return container;
}

void main() {
  group('Dashboard', () {
    testWidgets('Exibe o dashboard financeiro', (tester) async {
      await loadApp(tester);

      expect(find.text('Visão geral'), findsOneWidget);

      expect(find.text('Acompanhe sua saúde financeira'), findsOneWidget);

      expect(find.text('Resumo do mês atual'), findsOneWidget);
    });
  });

  group('Navegação', () {
    testWidgets('Navega para transações', (tester) async {
      await loadApp(tester);

      await tester.tap(find.byIcon(Icons.swap_horiz_rounded).first);

      await tester.pumpAndSettle();

      expect(find.text('Minhas transações'), findsOneWidget);
    });

    testWidgets('Navega para relatórios', (tester) async {
      await loadApp(tester);

      await tester.tap(find.byIcon(Icons.pie_chart_outline).first);

      await tester.pumpAndSettle();

      expect(find.text('Relatórios financeiros'), findsOneWidget);
    });

    testWidgets('Navega para metas', (tester) async {
      await loadApp(tester);

      await tester.tap(find.byIcon(Icons.flag_outlined).first);

      await tester.pumpAndSettle();

      expect(find.text('Minhas metas'), findsOneWidget);
    });

    testWidgets('Navega para orçamentos', (tester) async {
      await loadApp(tester);

      await tester.tap(
        find.byIcon(Icons.account_balance_wallet_outlined).first,
      );

      await tester.pumpAndSettle();

      expect(find.text('Meus orçamentos'), findsOneWidget);
    });

    testWidgets('Navega para configurações', (tester) async {
      await loadApp(tester);

      await tester.tap(find.byIcon(Icons.settings_outlined).first);

      await tester.pumpAndSettle();

      expect(find.text('Aparência'), findsOneWidget);
    });
  });

  group('Responsividade', () {
    testWidgets('Exibe NavigationRail no desktop', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));

      addTearDown(() => tester.binding.setSurfaceSize(null));

      await loadApp(tester);

      expect(find.byType(NavigationRail), findsOneWidget);
    });

    testWidgets('Exibe NavigationBar no celular', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));

      addTearDown(() => tester.binding.setSurfaceSize(null));

      await loadApp(tester);

      expect(find.byType(NavigationBar), findsOneWidget);
    });
  });

  group('Tema', () {
    test('Alterna entre os modos de tema', () {
      final container = ProviderContainer();

      addTearDown(container.dispose);

      final notifier = container.read(themeProvider.notifier);

      expect(container.read(themeProvider), ThemeMode.system);

      notifier.toggleTheme(true);

      expect(container.read(themeProvider), ThemeMode.dark);

      notifier.toggleTheme(false);

      expect(container.read(themeProvider), ThemeMode.light);

      notifier.setSystemTheme();

      expect(container.read(themeProvider), ThemeMode.system);
    });
  });

  group('Proteção de rotas', () {
    testWidgets('Usuário sem sessão visualiza o login', (tester) async {
      await loadApp(tester, authenticated: false);

      expect(find.text('Bem-vindo de volta!'), findsOneWidget);

      expect(find.text('Visão geral'), findsNothing);
    });

    testWidgets('Usuário sem sessão não acessa transações', (tester) async {
      final container = await loadApp(tester, authenticated: false);

      container.read(appRouterProvider).go('/transactions');

      await tester.pumpAndSettle();

      expect(find.text('Bem-vindo de volta!'), findsOneWidget);

      expect(find.text('Minhas transações'), findsNothing);
    });

    testWidgets('Usuário autenticado não retorna ao login', (tester) async {
      final container = await loadApp(tester);

      container.read(appRouterProvider).go('/login');

      await tester.pumpAndSettle();

      expect(find.text('Visão geral'), findsOneWidget);

      expect(find.text('Bem-vindo de volta!'), findsNothing);
    });

    testWidgets('Usuário sem sessão pode acessar cadastro', (tester) async {
      final container = await loadApp(tester, authenticated: false);

      container.read(appRouterProvider).go('/register');

      await tester.pumpAndSettle();

      expect(find.text('Crie sua conta'), findsOneWidget);
    });

    testWidgets('Usuário sem sessão pode recuperar senha', (tester) async {
      final container = await loadApp(tester, authenticated: false);

      container.read(appRouterProvider).go('/forgot-password');

      await tester.pumpAndSettle();

      expect(find.text('Esqueceu sua senha?'), findsOneWidget);
    });

    testWidgets('Bloqueia redefinição sem sessão', (tester) async {
      final container = await loadApp(tester, authenticated: false);

      container.read(appRouterProvider).go('/reset-password');

      await tester.pumpAndSettle();

      expect(find.text('Bem-vindo de volta!'), findsOneWidget);
    });
  });

  group('Perfil e encerramento da sessão', () {
    testWidgets('Exibe informações do usuário autenticado', (tester) async {
      final container = await loadApp(tester);

      container.read(appRouterProvider).go('/settings');

      await tester.pumpAndSettle();

      expect(find.text('Usuário Teste'), findsWidgets);

      expect(find.text('teste@example.com'), findsWidgets);

      expect(find.text('E-mail verificado'), findsOneWidget);
    });

    testWidgets('Exibe confirmação antes de sair', (tester) async {
      final container = await loadApp(tester);

      container.read(appRouterProvider).go('/settings');

      await tester.pumpAndSettle();

      final logout = find.text('Sair da conta');

      await tester.ensureVisible(logout);
      await tester.tap(logout);
      await tester.pumpAndSettle();

      expect(find.text('Sair da conta?'), findsOneWidget);

      expect(find.text('Cancelar'), findsOneWidget);

      expect(find.text('Sair'), findsOneWidget);
    });

    testWidgets('Cancelar logout mantém sessão ativa', (tester) async {
      final container = await loadApp(tester);

      container.read(appRouterProvider).go('/settings');

      await tester.pumpAndSettle();

      final logout = find.text('Sair da conta');

      await tester.ensureVisible(logout);
      await tester.tap(logout);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(
        container.read(authSessionStatusProvider),
        AuthSessionStatus.authenticated,
      );

      expect(find.text('Minha conta'), findsOneWidget);
    });

    testWidgets('Confirmar logout redireciona para login', (tester) async {
      final container = await loadApp(tester);

      container.read(appRouterProvider).go('/settings');

      await tester.pumpAndSettle();

      final logout = find.text('Sair da conta');

      await tester.ensureVisible(logout);
      await tester.tap(logout);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sair'));
      await tester.pumpAndSettle();

      expect(
        container.read(authSessionStatusProvider),
        AuthSessionStatus.unauthenticated,
      );

      expect(find.text('Bem-vindo de volta!'), findsOneWidget);
    });

    testWidgets('Bloqueia dashboard após logout', (tester) async {
      final container = await loadApp(tester);

      await container.read(authControllerProvider.notifier).signOut();

      await tester.pumpAndSettle();

      container.read(appRouterProvider).go('/');

      await tester.pumpAndSettle();

      expect(find.text('Bem-vindo de volta!'), findsOneWidget);

      expect(find.text('Visão geral'), findsNothing);
    });
  });
}
