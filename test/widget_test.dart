import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/app.dart';
import 'package:finantrack/core/theme/theme_provider.dart';

void main() {
  testWidgets('Exibe a tela inicial do FinanTrack', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: FinanTrackApp()));

    expect(find.text('FinanTrack'), findsOneWidget);

    expect(find.text('Bem-vindo ao FinanTrack!'), findsOneWidget);

    expect(find.text('Suas finanças, sob controle.'), findsOneWidget);
  });

  test('Alterna entre os temas claro e escuro', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(themeProvider), ThemeMode.system);

    container.read(themeProvider.notifier).toggleTheme(true);

    expect(container.read(themeProvider), ThemeMode.dark);

    container.read(themeProvider.notifier).toggleTheme(false);

    expect(container.read(themeProvider), ThemeMode.light);

    container.read(themeProvider.notifier).setSystemTheme();

    expect(container.read(themeProvider), ThemeMode.system);
  });
}
