import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';
import 'package:finantrack/features/categories/presentation/providers/category_filter_provider.dart';
import 'package:finantrack/features/categories/presentation/widgets/category_filter_bar.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [currentUserProvider.overrideWith((ref) => null)],
    );
  });

  Future<void> loadWidget(WidgetTester tester, {double width = 800}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 800);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());

      container.dispose();
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: CategoryFilterBar()),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  final searchField = find.byKey(const ValueKey('category-search-field'));

  testWidgets('displays search field and filter chips', (tester) async {
    await loadWidget(tester);

    expect(searchField, findsOneWidget);
    expect(find.text('Todas'), findsOneWidget);
    expect(find.text('Receitas'), findsOneWidget);
    expect(find.text('Despesas'), findsOneWidget);
  });

  testWidgets('starts with all categories selected', (tester) async {
    await loadWidget(tester);

    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Todas'),
    );

    expect(chip.selected, isTrue);
  });

  testWidgets('updates search provider', (tester) async {
    await loadWidget(tester);

    await tester.enterText(searchField, 'Academia');
    await tester.pumpAndSettle();

    expect(container.read(categoryFilterProvider).search, 'Academia');
  });

  testWidgets('selects income filter', (tester) async {
    await loadWidget(tester);

    await tester.tap(find.text('Receitas'));
    await tester.pumpAndSettle();

    expect(container.read(categoryFilterProvider).type, TransactionType.income);
  });

  testWidgets('selects expense filter', (tester) async {
    await loadWidget(tester);

    await tester.tap(find.text('Despesas'));
    await tester.pumpAndSettle();

    expect(
      container.read(categoryFilterProvider).type,
      TransactionType.expense,
    );
  });

  testWidgets('clears type filter with Todas', (tester) async {
    await loadWidget(tester);

    await tester.tap(find.text('Despesas'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Todas'));
    await tester.pumpAndSettle();

    expect(container.read(categoryFilterProvider).type, isNull);
  });

  testWidgets('clears search using suffix button', (tester) async {
    await loadWidget(tester);

    await tester.enterText(searchField, 'Academia');
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Limpar pesquisa'));

    await tester.pumpAndSettle();

    expect(container.read(categoryFilterProvider).search, isEmpty);

    final field = tester.widget<TextField>(searchField);

    expect(field.controller?.text, isEmpty);
  });

  testWidgets('clears all active filters', (tester) async {
    await loadWidget(tester);

    await tester.enterText(searchField, 'Academia');
    await tester.tap(find.text('Despesas'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Limpar filtros'));
    await tester.pumpAndSettle();

    expect(container.read(categoryFilterProvider).hasActiveFilters, isFalse);
  });

  testWidgets('synchronizes external search changes', (tester) async {
    await loadWidget(tester);

    container.read(categoryFilterProvider.notifier).setSearch('Viagens');

    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(searchField);

    expect(field.controller?.text, 'Viagens');
  });

  testWidgets('hides clear button without active filters', (tester) async {
    await loadWidget(tester);

    expect(find.text('Limpar filtros'), findsNothing);
  });

  testWidgets('supports narrow mobile screen', (tester) async {
    await loadWidget(tester, width: 320);

    expect(tester.takeException(), isNull);
  });
}
