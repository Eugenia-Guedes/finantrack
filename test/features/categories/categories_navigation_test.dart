import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finantrack/core/router/app_router.dart';
import 'package:finantrack/features/categories/presentation/screens/categories_screen.dart';

import '../../widget_test.dart' show loadApp;

void main() {
  Future<void> resize(WidgetTester t, Size size) async {
    await t.binding.setSurfaceSize(size);
    addTearDown(() => t.binding.setSurfaceSize(null));
  }

  Future<void> more(WidgetTester t) async {
    await t.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.more_horiz),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('desktop has seven destinations and opens categories', (t) async {
    await resize(t, const Size(1280, 900));
    await loadApp(t);
    final rail = find.byType(NavigationRail);
    expect(t.widget<NavigationRail>(rail).destinations.length, 7);
    await t.tap(
      find.descendant(of: rail, matching: find.byIcon(Icons.category_outlined)),
    );
    await t.pumpAndSettle();
    expect(find.byType(CategoriesScreen), findsOneWidget);
    expect(t.widget<NavigationRail>(rail).selectedIndex, 2);
  });
  testWidgets('mobile has five destinations and opens More menu', (t) async {
    await resize(t, const Size(390, 844));
    await loadApp(t);
    expect(
      t.widget<NavigationBar>(find.byType(NavigationBar)).destinations.length,
      5,
    );
    await more(t);
    expect(find.text('Mais opções'), findsOneWidget);
    for (final route in ['/categories', '/budgets', '/settings']) {
      expect(find.byKey(ValueKey('more-menu-$route')), findsOneWidget);
    }
  });
  for (final entry in {
    '/categories': 'Minhas categorias',
    '/budgets': 'Meus orçamentos',
    '/settings': 'Aparência',
  }.entries) {
    testWidgets('mobile opens ${entry.key}', (t) async {
      await resize(t, const Size(390, 844));
      await loadApp(t);
      await more(t);
      await t.tap(find.byKey(ValueKey('more-menu-${entry.key}')));
      await t.pumpAndSettle();
      expect(find.text(entry.value), findsOneWidget);
      expect(
        t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        4,
      );
    });
  }
  testWidgets('More menu highlights current category route', (t) async {
    await resize(t, const Size(390, 844));
    final container = await loadApp(t);
    container.read(appRouterProvider).go('/categories');
    await t.pumpAndSettle();
    await more(t);
    expect(
      t
          .widget<ListTile>(find.byKey(const ValueKey('more-menu-/categories')))
          .selected,
      isTrue,
    );
  });
  testWidgets('categories route requires authentication', (t) async {
    final container = await loadApp(t, authenticated: false);
    container.read(appRouterProvider).go('/categories');
    await t.pumpAndSettle();
    expect(find.text('Bem-vindo de volta!'), findsOneWidget);
    expect(find.byType(CategoriesScreen), findsNothing);
  });
}
