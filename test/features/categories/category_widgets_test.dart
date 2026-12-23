import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/categories/domain/models/category_summary.dart';
import 'package:finantrack/features/categories/domain/models/financial_category.dart';
import 'package:finantrack/features/categories/presentation/widgets/category_avatar.dart';
import 'package:finantrack/features/categories/presentation/widgets/category_summary_cards.dart';
import 'package:finantrack/features/categories/presentation/widgets/category_list_item.dart';
import 'package:finantrack/features/categories/presentation/widgets/category_empty_state.dart';
import 'package:finantrack/features/categories/presentation/widgets/category_icon_picker.dart';
import 'package:finantrack/features/categories/presentation/widgets/category_color_picker.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

void main() {
  const customCategory = FinancialCategory(
    id: 'custom-001',
    userId: 'test-user-001',
    name: 'Academia',
    type: TransactionType.expense,
    icon: 'fitness_center',
    color: '#8B5CF6',
  );

  const defaultCategory = FinancialCategory(
    id: 'default-001',
    userId: 'test-user-001',
    name: 'Salário',
    type: TransactionType.income,
    icon: 'wallet',
    color: '#10B981',
    isDefault: true,
  );

  const summary = CategorySummary(
    incomeCount: 6,
    expenseCount: 14,
    defaultCount: 18,
    customCount: 2,
  );

  Future<void> pumpComponent(
    WidgetTester tester,
    Widget child, {
    double width = 800,
    double height = 1000,
    bool dark = false,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          useMaterial3: true,
          brightness: dark ? Brightness.dark : Brightness.light,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('CategoryAvatar', () {
    testWidgets('displays selected icon', (tester) async {
      await pumpComponent(
        tester,
        const CategoryAvatar(icon: 'fitness_center', color: '#8B5CF6'),
      );

      expect(find.byIcon(Icons.fitness_center), findsOneWidget);
    });

    testWidgets('displays selected color', (tester) async {
      await pumpComponent(
        tester,
        const CategoryAvatar(icon: 'fitness_center', color: '#8B5CF6'),
      );

      final icon = tester.widget<Icon>(find.byIcon(Icons.fitness_center));

      expect(icon.color, const Color(0xFF8B5CF6));
    });

    testWidgets('uses fallback icon', (tester) async {
      await pumpComponent(
        tester,
        const CategoryAvatar(icon: 'unknown_icon', color: '#059669'),
      );

      expect(find.byIcon(Icons.category), findsOneWidget);
    });

    testWidgets('uses fallback color', (tester) async {
      await pumpComponent(
        tester,
        const CategoryAvatar(icon: 'wallet', color: 'invalid'),
      );

      final icon = tester.widget<Icon>(find.byIcon(Icons.wallet));

      expect(icon.color, const Color(0xFF059669));
    });

    testWidgets('supports custom size', (tester) async {
      await pumpComponent(
        tester,
        const CategoryAvatar(icon: 'wallet', color: '#059669', size: 80),
      );

      expect(tester.getSize(find.byType(CategoryAvatar)), const Size(80, 80));
    });
  });

  group('CategorySummaryCards', () {
    testWidgets('displays summary labels', (tester) async {
      await pumpComponent(tester, const CategorySummaryCards(summary: summary));

      expect(find.text('Total de categorias'), findsOneWidget);

      expect(find.text('Receitas'), findsOneWidget);
      expect(find.text('Despesas'), findsOneWidget);
    });

    testWidgets('displays correct counts', (tester) async {
      await pumpComponent(tester, const CategorySummaryCards(summary: summary));

      expect(find.text('20'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      expect(find.text('14'), findsOneWidget);
      expect(find.text('2 personalizadas'), findsOneWidget);
    });

    testWidgets('displays three cards', (tester) async {
      await pumpComponent(tester, const CategorySummaryCards(summary: summary));

      expect(find.byType(Card), findsNWidgets(3));
    });

    testWidgets('supports narrow mobile screen', (tester) async {
      await pumpComponent(
        tester,
        const CategorySummaryCards(summary: summary),
        width: 320,
        height: 568,
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('supports dark theme', (tester) async {
      await pumpComponent(
        tester,
        const CategorySummaryCards(summary: summary),
        dark: true,
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(Card), findsNWidgets(3));
    });
  });

  group('CategoryListItem', () {
    testWidgets('displays custom category information', (tester) async {
      await pumpComponent(
        tester,
        CategoryListItem(
          category: customCategory,
          onEdit: () {},
          onDelete: () {},
        ),
      );

      expect(find.text('Academia'), findsOneWidget);
      expect(find.text('Despesa'), findsOneWidget);
      expect(find.text('Personalizada'), findsOneWidget);
    });

    testWidgets('displays default category information', (tester) async {
      await pumpComponent(
        tester,
        CategoryListItem(
          category: defaultCategory,
          onEdit: () {},
          onDelete: () {},
        ),
      );

      expect(find.text('Salário'), findsOneWidget);
      expect(find.text('Receita'), findsOneWidget);
      expect(find.text('Padrão'), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    });

    testWidgets('custom category offers edit and delete', (tester) async {
      await pumpComponent(
        tester,
        CategoryListItem(
          category: customCategory,
          onEdit: () {},
          onDelete: () {},
        ),
      );

      await tester.tap(find.byTooltip('Opções da categoria'));

      await tester.pumpAndSettle();

      expect(find.text('Editar'), findsOneWidget);
      expect(find.text('Excluir'), findsOneWidget);
    });

    testWidgets('default category cannot be deleted', (tester) async {
      await pumpComponent(
        tester,
        CategoryListItem(
          category: defaultCategory,
          onEdit: () {},
          onDelete: () {},
        ),
      );

      await tester.tap(find.byTooltip('Opções da categoria'));

      await tester.pumpAndSettle();

      expect(find.text('Editar'), findsOneWidget);
      expect(find.text('Excluir'), findsNothing);
    });

    testWidgets('calls edit callback', (tester) async {
      var edited = false;

      await pumpComponent(
        tester,
        CategoryListItem(
          category: customCategory,
          onEdit: () => edited = true,
          onDelete: () {},
        ),
      );

      await tester.tap(find.byTooltip('Opções da categoria'));

      await tester.pumpAndSettle();

      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();

      expect(edited, isTrue);
    });

    testWidgets('calls delete callback', (tester) async {
      var deleted = false;

      await pumpComponent(
        tester,
        CategoryListItem(
          category: customCategory,
          onEdit: () {},
          onDelete: () => deleted = true,
        ),
      );

      await tester.tap(find.byTooltip('Opções da categoria'));

      await tester.pumpAndSettle();

      await tester.tap(find.text('Excluir'));
      await tester.pumpAndSettle();

      expect(deleted, isTrue);
    });

    testWidgets('disables menu during operation', (tester) async {
      await pumpComponent(
        tester,
        CategoryListItem(
          category: customCategory,
          enabled: false,
          onEdit: () {},
          onDelete: () {},
        ),
      );

      final menu = tester.widget(
        find.byWidgetPredicate((widget) => widget is PopupMenuButton),
      ) as PopupMenuButton;

      expect(menu.enabled, isFalse);
    });

    testWidgets('supports narrow mobile screen', (tester) async {
      await pumpComponent(
        tester,
        CategoryListItem(
          category: customCategory,
          onEdit: () {},
          onDelete: () {},
        ),
        width: 320,
        height: 568,
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('CategoryEmptyState', () {
    testWidgets('displays empty category state', (tester) async {
      await pumpComponent(
        tester,
        CategoryEmptyState(
          hasActiveFilters: false,
          onClearFilters: () {},
          onCreate: () {},
        ),
      );

      expect(find.text('Nenhuma categoria cadastrada'), findsOneWidget);

      expect(find.text('Nova categoria'), findsOneWidget);
    });

    testWidgets('displays empty search state', (tester) async {
      await pumpComponent(
        tester,
        CategoryEmptyState(
          hasActiveFilters: true,
          onClearFilters: () {},
          onCreate: () {},
        ),
      );

      expect(find.text('Nenhuma categoria encontrada'), findsOneWidget);

      expect(find.text('Limpar filtros'), findsOneWidget);
    });

    testWidgets('calls create callback', (tester) async {
      var created = false;

      await pumpComponent(
        tester,
        CategoryEmptyState(
          hasActiveFilters: false,
          onClearFilters: () {},
          onCreate: () => created = true,
        ),
      );

      await tester.tap(find.text('Nova categoria'));
      await tester.pumpAndSettle();

      expect(created, isTrue);
    });

    testWidgets('calls clear filters callback', (tester) async {
      var cleared = false;

      await pumpComponent(
        tester,
        CategoryEmptyState(
          hasActiveFilters: true,
          onClearFilters: () => cleared = true,
          onCreate: () {},
        ),
      );

      await tester.tap(find.text('Limpar filtros'));
      await tester.pumpAndSettle();

      expect(cleared, isTrue);
    });
  });

  group('CategoryIconPicker', () {
    testWidgets('displays all 48 icons', (tester) async {
      await pumpComponent(
        tester,
        CategoryIconPicker(
          selectedIcon: 'fitness_center',
          selectedColor: '#8B5CF6',
          onChanged: (_) {},
        ),
      );

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is InkWell &&
              widget.key is ValueKey<String> &&
              (widget.key as ValueKey<String>).value.startsWith(
                'category-icon-',
              ),
        ),
        findsNWidgets(48),
      );
    });

    testWidgets('displays selected icon label', (tester) async {
      await pumpComponent(
        tester,
        CategoryIconPicker(
          selectedIcon: 'fitness_center',
          selectedColor: '#8B5CF6',
          onChanged: (_) {},
        ),
      );

      expect(find.text('Selecionado: Academia'), findsOneWidget);
    });

    testWidgets('calls callback when selecting icon', (tester) async {
      String? selected;

      await pumpComponent(
        tester,
        CategoryIconPicker(
          selectedIcon: 'fitness_center',
          selectedColor: '#8B5CF6',
          onChanged: (value) => selected = value,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('category-icon-wallet')));

      await tester.pumpAndSettle();

      expect(selected, 'wallet');
    });

    testWidgets('prevents selection when disabled', (tester) async {
      String? selected;

      await pumpComponent(
        tester,
        CategoryIconPicker(
          selectedIcon: 'fitness_center',
          selectedColor: '#8B5CF6',
          enabled: false,
          onChanged: (value) => selected = value,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('category-icon-wallet')));

      await tester.pumpAndSettle();

      expect(selected, isNull);
    });

    testWidgets('supports mobile layout', (tester) async {
      await pumpComponent(
        tester,
        CategoryIconPicker(
          selectedIcon: 'fitness_center',
          selectedColor: '#8B5CF6',
          onChanged: (_) {},
        ),
        width: 320,
        height: 568,
      );

      expect(tester.takeException(), isNull);
    });
  });

  group('CategoryColorPicker', () {
    testWidgets('displays all 24 colors', (tester) async {
      await pumpComponent(
        tester,
        CategoryColorPicker(selectedColor: '#8B5CF6', onChanged: (_) {}),
      );

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is InkWell &&
              widget.key is ValueKey<String> &&
              (widget.key as ValueKey<String>).value.startsWith(
                'category-color-',
              ),
        ),
        findsNWidgets(24),
      );
    });

    testWidgets('displays selected color label', (tester) async {
      await pumpComponent(
        tester,
        CategoryColorPicker(selectedColor: '#8B5CF6', onChanged: (_) {}),
      );

      expect(find.text('Selecionada: Violeta'), findsOneWidget);
    });

    testWidgets('displays selected color checkmark', (tester) async {
      await pumpComponent(
        tester,
        CategoryColorPicker(selectedColor: '#8B5CF6', onChanged: (_) {}),
      );

      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('calls callback when selecting color', (tester) async {
      String? selected;

      await pumpComponent(
        tester,
        CategoryColorPicker(
          selectedColor: '#8B5CF6',
          onChanged: (value) => selected = value,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('category-color-#059669')));

      await tester.pumpAndSettle();

      expect(selected, '#059669');
    });

    testWidgets('prevents selection when disabled', (tester) async {
      String? selected;

      await pumpComponent(
        tester,
        CategoryColorPicker(
          selectedColor: '#8B5CF6',
          enabled: false,
          onChanged: (value) => selected = value,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('category-color-#059669')));

      await tester.pumpAndSettle();

      expect(selected, isNull);
    });

    testWidgets('supports lowercase selected color', (tester) async {
      await pumpComponent(
        tester,
        CategoryColorPicker(selectedColor: '#8b5cf6', onChanged: (_) {}),
      );

      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('supports dark mobile layout', (tester) async {
      await pumpComponent(
        tester,
        CategoryColorPicker(selectedColor: '#8B5CF6', onChanged: (_) {}),
        width: 320,
        height: 568,
        dark: true,
      );

      expect(tester.takeException(), isNull);
    });
  });
}
