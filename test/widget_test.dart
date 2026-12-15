import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/app.dart';
import 'package:finantrack/core/router/app_router.dart';
import 'package:finantrack/core/theme/theme_provider.dart';

void main() {
  Future<void> loadApp(WidgetTester tester) async {
    appRouter.go('/');

    await tester.pumpWidget(const ProviderScope(child: FinanTrackApp()));

    await tester.pumpAndSettle();
  }

  group('Dashboard', () {
    testWidgets('Exibe a tela inicial corretamente', (tester) async {
      await loadApp(tester);

      expect(find.text('Visão geral'), findsOneWidget);

      expect(find.text('Acompanhe sua saúde financeira'), findsOneWidget);

      expect(find.text('Dados demonstrativos'), findsOneWidget);
    });
  });

  group('Navegação', () {
    testWidgets('Navega para Transações', (tester) async {
      await loadApp(tester);

      await tester.tap(find.byIcon(Icons.swap_horiz_rounded).first);

      await tester.pumpAndSettle();

      expect(find.text('Minhas transações'), findsOneWidget);
    });

    testWidgets('Navega para Relatórios', (tester) async {
      await loadApp(tester);

      await tester.tap(find.byIcon(Icons.pie_chart_outline).first);

      await tester.pumpAndSettle();

      expect(find.text('Relatórios financeiros'), findsOneWidget);
    });

    testWidgets('Navega para Metas', (tester) async {
      await loadApp(tester);

      await tester.tap(find.byIcon(Icons.flag_outlined).first);

      await tester.pumpAndSettle();

      expect(find.text('Minhas metas'), findsOneWidget);
    });

    testWidgets('Navega para Orçamentos', (tester) async {
      await loadApp(tester);

      await tester.tap(
        find.byIcon(Icons.account_balance_wallet_outlined).first,
      );

      await tester.pumpAndSettle();

      expect(find.text('Meus orçamentos'), findsOneWidget);
    });

    testWidgets('Navega para Configurações', (tester) async {
      await loadApp(tester);

      await tester.tap(find.byIcon(Icons.settings_outlined).first);

      await tester.pumpAndSettle();

      expect(find.text('Aparência'), findsOneWidget);
    });
  });

  group('Responsividade', () {
    testWidgets('Exibe menu lateral no computador', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));

      addTearDown(() => tester.binding.setSurfaceSize(null));

      await loadApp(tester);

      expect(find.byType(NavigationRail), findsOneWidget);

      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('Exibe menu inferior no celular', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));

      addTearDown(() => tester.binding.setSurfaceSize(null));

      await loadApp(tester);

      expect(find.byType(NavigationBar), findsOneWidget);

      expect(find.byType(NavigationRail), findsNothing);
    });
  });

  group('Gerenciamento de tema', () {
    test('Alterna entre tema claro, escuro e sistema', () {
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
}
