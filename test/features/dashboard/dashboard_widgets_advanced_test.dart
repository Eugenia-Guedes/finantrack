import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/core/utils/currency_formatter.dart';
import 'package:finantrack/core/theme/app_colors.dart';
import 'package:finantrack/features/dashboard/domain/models/financial_summary.dart';
import 'package:finantrack/features/dashboard/domain/models/monthly_balance.dart';
import 'package:finantrack/features/dashboard/domain/models/category_expense.dart';
import 'package:finantrack/features/dashboard/domain/models/recent_transaction.dart';
import 'package:finantrack/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:finantrack/features/dashboard/presentation/widgets/monthly_chart.dart';
import 'package:finantrack/features/dashboard/presentation/widgets/category_chart.dart';
import 'package:finantrack/features/dashboard/presentation/widgets/recent_transactions_list.dart';

void main() {
  Future<void> loadWidget(
    WidgetTester tester,
    Widget widget, {
    double width = 1000,
    Brightness brightness = Brightness.light,
  }) async {
    await tester.binding.setSurfaceSize(Size(width, 1200));

    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());

      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness, useMaterial3: true),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(padding: const EdgeInsets.all(16), child: widget),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  RecentTransaction createTransaction({
    String id = 'transaction-001',
    String description = 'Supermercado',
    String category = 'Alimentação',
    double amount = 150,
    TransactionType type = TransactionType.expense,
    DateTime? date,
    String categoryIcon = 'restaurant',
    String categoryColor = '#3B82F6',
  }) {
    return RecentTransaction(
      id: id,
      description: description,
      category: category,
      amount: amount,
      type: type,
      date: date ?? DateTime(2026, 12, 18),
      categoryIcon: categoryIcon,
      categoryColor: categoryColor,
    );
  }

  // ==================================================
  // BALANCE CARD — 8 TESTES
  // ==================================================

  group('BalanceCard - Comportamento avançado', () {
    testWidgets('Diferencia saldo acumulado do resultado mensal', (
      tester,
    ) async {
      await loadWidget(
        tester,
        const BalanceCard(
          summary: FinancialSummary(
            totalIncome: 3000,
            totalExpenses: 1000,
            accumulatedBalance: 7000,
          ),
        ),
      );

      expect(find.text(CurrencyFormatter.format(7000)), findsOneWidget);

      expect(find.text('+ ${CurrencyFormatter.format(2000)}'), findsOneWidget);

      expect(find.text('66,7%'), findsOneWidget);
    });

    testWidgets('Exibe mensagem de economia positiva', (tester) async {
      await loadWidget(
        tester,
        const BalanceCard(
          summary: FinancialSummary(totalIncome: 5000, totalExpenses: 1000),
        ),
      );

      expect(find.text('Você gastou menos do que recebeu.'), findsOneWidget);

      expect(find.byIcon(Icons.trending_up), findsOneWidget);

      final indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      expect(indicator.value, closeTo(0.8, 0.0001));
    });

    testWidgets('Exibe taxa negativa e indicador zerado', (tester) async {
      await loadWidget(
        tester,
        const BalanceCard(
          summary: FinancialSummary(totalIncome: 2000, totalExpenses: 3000),
        ),
      );

      expect(find.text('-50,0%'), findsOneWidget);

      expect(find.text('Suas despesas superaram as receitas.'), findsOneWidget);

      expect(find.byIcon(Icons.trending_down), findsOneWidget);

      final indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      expect(indicator.value, 0);
    });

    testWidgets('Exibe equilíbrio entre receitas e despesas', (tester) async {
      await loadWidget(
        tester,
        const BalanceCard(
          summary: FinancialSummary(totalIncome: 3000, totalExpenses: 3000),
        ),
      );

      expect(find.text('0,0%'), findsOneWidget);

      expect(
        find.text('Suas receitas e despesas estão equilibradas.'),
        findsOneWidget,
      );

      expect(find.byIcon(Icons.trending_flat), findsOneWidget);
    });

    testWidgets('Exibe economia de 100 por cento sem despesas', (tester) async {
      await loadWidget(
        tester,
        const BalanceCard(
          summary: FinancialSummary(totalIncome: 3000, totalExpenses: 0),
        ),
      );

      expect(find.text('100,0%'), findsOneWidget);

      final indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      expect(indicator.value, 1);
    });

    testWidgets('Oculta indicador quando existem apenas despesas', (
      tester,
    ) async {
      await loadWidget(
        tester,
        const BalanceCard(
          summary: FinancialSummary(totalIncome: 0, totalExpenses: 500),
        ),
      );

      expect(find.text('—'), findsOneWidget);

      expect(find.byType(LinearProgressIndicator), findsNothing);

      expect(
        find.text('Nenhuma receita registrada neste mês.'),
        findsOneWidget,
      );
    });

    testWidgets('Trata conta sem movimentações', (tester) async {
      await loadWidget(
        tester,
        const BalanceCard(
          summary: FinancialSummary(totalIncome: 0, totalExpenses: 0),
        ),
      );

      expect(find.text('—'), findsOneWidget);

      expect(find.text('Nenhuma movimentação neste mês.'), findsOneWidget);

      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('Suporta valores elevados em tela compacta escura', (
      tester,
    ) async {
      await loadWidget(
        tester,
        const BalanceCard(
          summary: FinancialSummary(
            totalIncome: 999999999.99,
            totalExpenses: 0,
          ),
        ),
        width: 320,
        brightness: Brightness.dark,
      );

      expect(find.text(CurrencyFormatter.format(999999999.99)), findsOneWidget);

      expect(tester.takeException(), isNull);
    });
  });

  // ==================================================
  // MONTHLY CHART — 6 TESTES
  // ==================================================

  group('MonthlyChart - Comportamento avançado', () {
    testWidgets('Trata lista de meses vazia', (tester) async {
      await loadWidget(tester, const MonthlyChart(monthlyBalances: []));

      expect(find.text('Nenhuma movimentação no período.'), findsOneWidget);

      expect(find.byType(BarChart), findsNothing);
    });

    testWidgets('Utiliza escala positiva para meses zerados', (tester) async {
      await loadWidget(
        tester,
        const MonthlyChart(
          monthlyBalances: [
            MonthlyBalance(month: 'Nov', income: 0, expenses: 0),
            MonthlyBalance(month: 'Dez', income: 0, expenses: 0),
          ],
        ),
      );

      final chart = tester.widget<BarChart>(find.byType(BarChart));

      expect(chart.data.minY, 0);
      expect(chart.data.maxY, 100);

      expect(chart.data.gridData.horizontalInterval, 25);

      expect(chart.data.barTouchData.enabled, isFalse);
    });

    testWidgets('Suporta movimentações de um centavo', (tester) async {
      await loadWidget(
        tester,
        const MonthlyChart(
          monthlyBalances: [
            MonthlyBalance(month: 'Dez', income: 0.01, expenses: 0),
          ],
        ),
      );

      final chart = tester.widget<BarChart>(find.byType(BarChart));

      expect(chart.data.maxY, closeTo(0.01, 0.000001));

      expect(
        chart.data.barGroups.first.barRods.first.toY,
        closeTo(0.01, 0.000001),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('Ajusta escala para movimentações elevadas', (tester) async {
      await loadWidget(
        tester,
        const MonthlyChart(
          monthlyBalances: [
            MonthlyBalance(month: 'Dez', income: 50000, expenses: 30000),
          ],
        ),
      );

      final chart = tester.widget<BarChart>(find.byType(BarChart));

      expect(chart.data.maxY, 60000);

      expect(chart.data.gridData.horizontalInterval, 20000);
    });

    testWidgets('Representa corretamente receitas e despesas', (tester) async {
      await loadWidget(
        tester,
        const MonthlyChart(
          monthlyBalances: [
            MonthlyBalance(month: 'Nov', income: 3000, expenses: 1500),
            MonthlyBalance(month: 'Dez', income: 7500, expenses: 400),
          ],
        ),
      );

      final chart = tester.widget<BarChart>(find.byType(BarChart));

      expect(chart.data.barGroups.length, 2);

      final december = chart.data.barGroups.last;

      expect(december.barRods.length, 2);
      expect(december.barRods[0].toY, 7500);
      expect(december.barRods[1].toY, 400);

      expect(chart.data.barTouchData.enabled, isTrue);
    });

    testWidgets('Exibe seis meses em tela compacta escura', (tester) async {
      await loadWidget(
        tester,
        const MonthlyChart(
          monthlyBalances: [
            MonthlyBalance(month: 'Jul', income: 1000, expenses: 500),
            MonthlyBalance(month: 'Ago', income: 2000, expenses: 800),
            MonthlyBalance(month: 'Set', income: 3000, expenses: 1000),
            MonthlyBalance(month: 'Out', income: 4000, expenses: 2000),
            MonthlyBalance(month: 'Nov', income: 5000, expenses: 2500),
            MonthlyBalance(month: 'Dez', income: 7500, expenses: 400),
          ],
        ),
        width: 320,
        brightness: Brightness.dark,
      );

      final chart = tester.widget<BarChart>(find.byType(BarChart));

      expect(chart.data.barGroups.length, 6);

      expect(chart.data.barGroups.first.barRods.first.width, 7);

      expect(tester.takeException(), isNull);
    });
  });

  // ==================================================
  // CATEGORY CHART — 7 TESTES
  // ==================================================

  group('CategoryChart - Comportamento avançado', () {
    testWidgets('Exibe categoria única com 100 por cento', (tester) async {
      await loadWidget(
        tester,
        const CategoryChart(
          categories: [
            CategoryExpense(
              name: 'Alimentação',
              amount: 400,
              colorValue: 0xFF3B82F6,
            ),
          ],
        ),
      );

      final chart = tester.widget<PieChart>(find.byType(PieChart));

      expect(chart.data.sections.length, 1);
      expect(chart.data.sectionsSpace, 0);
      expect(chart.data.sections.first.title, '100%');

      expect(find.text('100%'), findsOneWidget);
    });

    testWidgets('Ignora categorias zeradas ou inválidas', (tester) async {
      await loadWidget(
        tester,
        const CategoryChart(
          categories: [
            CategoryExpense(
              name: 'Válida',
              amount: 500,
              colorValue: 0xFF059669,
            ),
            CategoryExpense(name: 'Zerada', amount: 0, colorValue: 0xFF64748B),
            CategoryExpense(
              name: 'Negativa',
              amount: -100,
              colorValue: 0xFFEF4444,
            ),
            CategoryExpense(
              name: 'Inválida',
              amount: double.nan,
              colorValue: 0xFF64748B,
            ),
          ],
        ),
      );

      expect(find.text('Válida'), findsOneWidget);
      expect(find.text('Zerada'), findsNothing);
      expect(find.text('Negativa'), findsNothing);
      expect(find.text('Inválida'), findsNothing);

      final chart = tester.widget<PieChart>(find.byType(PieChart));

      expect(chart.data.sections.length, 1);
    });

    testWidgets('Exibe estado vazio quando todos os valores são zero', (
      tester,
    ) async {
      await loadWidget(
        tester,
        const CategoryChart(
          categories: [
            CategoryExpense(
              name: 'Alimentação',
              amount: 0,
              colorValue: 0xFF3B82F6,
            ),
          ],
        ),
      );

      expect(find.text('Nenhuma despesa registrada'), findsOneWidget);

      expect(find.byType(PieChart), findsNothing);
    });

    testWidgets('Oculta percentual pequeno apenas no gráfico', (tester) async {
      await loadWidget(
        tester,
        const CategoryChart(
          categories: [
            CategoryExpense(
              name: 'Moradia',
              amount: 950,
              colorValue: 0xFF059669,
            ),
            CategoryExpense(name: 'Lazer', amount: 50, colorValue: 0xFFEC4899),
          ],
        ),
      );

      final chart = tester.widget<PieChart>(find.byType(PieChart));

      expect(chart.data.sections[0].showTitle, isTrue);
      expect(chart.data.sections[1].showTitle, isFalse);

      expect(find.text('Lazer'), findsOneWidget);
      expect(find.text('5%'), findsOneWidget);
    });

    testWidgets('Ordena categorias sem modificar a lista original', (
      tester,
    ) async {
      final categories = [
        const CategoryExpense(
          name: 'Menor',
          amount: 100,
          colorValue: 0xFFEF4444,
        ),
        const CategoryExpense(
          name: 'Maior',
          amount: 900,
          colorValue: 0xFF059669,
        ),
      ];

      await loadWidget(tester, CategoryChart(categories: categories));

      final chart = tester.widget<PieChart>(find.byType(PieChart));

      expect(chart.data.sections.first.value, 900);
      expect(chart.data.sections.last.value, 100);

      expect(categories.first.name, 'Menor');

      expect(
        tester.getTopLeft(find.text('Maior')).dy,
        lessThan(tester.getTopLeft(find.text('Menor')).dy),
      );
    });

    testWidgets('Formata percentuais fracionários em português', (
      tester,
    ) async {
      await loadWidget(
        tester,
        const CategoryChart(
          categories: [
            CategoryExpense(
              name: 'Moradia',
              amount: 625,
              colorValue: 0xFF059669,
            ),
            CategoryExpense(
              name: 'Alimentação',
              amount: 375,
              colorValue: 0xFF3B82F6,
            ),
          ],
        ),
      );

      expect(find.text('62,5%'), findsOneWidget);
      expect(find.text('37,5%'), findsOneWidget);

      expect(find.text(CurrencyFormatter.format(1000)), findsOneWidget);
    });

    testWidgets('Suporta valores elevados em tela compacta escura', (
      tester,
    ) async {
      await loadWidget(
        tester,
        const CategoryChart(
          categories: [
            CategoryExpense(
              name: 'Categoria com descrição extensa',
              amount: 999999999.99,
              colorValue: 0xFF059669,
            ),
          ],
        ),
        width: 320,
        brightness: Brightness.dark,
      );

      expect(
        find.text(CurrencyFormatter.format(999999999.99)),
        findsNWidgets(2),
      );

      expect(tester.takeException(), isNull);
    });
  });

  // ==================================================
  // RECENT TRANSACTIONS LIST — 7 TESTES
  // ==================================================

  group('RecentTransactionsList - Comportamento avançado', () {
    testWidgets('Identifica transações pelas chaves individuais', (
      tester,
    ) async {
      await loadWidget(
        tester,
        RecentTransactionsList(
          transactions: [
            createTransaction(id: '001'),
            createTransaction(id: '002'),
          ],
        ),
      );

      expect(
        find.byKey(const ValueKey('recent-transaction-001')),
        findsOneWidget,
      );

      expect(
        find.byKey(const ValueKey('recent-transaction-002')),
        findsOneWidget,
      );
    });

    testWidgets('Exibe sinal positivo para receitas', (tester) async {
      await loadWidget(
        tester,
        RecentTransactionsList(
          transactions: [
            createTransaction(
              description: 'Salário',
              category: 'Salário',
              categoryIcon: 'wallet',
              categoryColor: '#10B981',
              amount: 7500,
              type: TransactionType.income,
            ),
          ],
        ),
      );

      expect(find.text('+ ${CurrencyFormatter.format(7500)}'), findsOneWidget);

      expect(find.byIcon(Icons.wallet), findsOneWidget);
    });

    testWidgets('Exibe sinal negativo para despesas', (tester) async {
      await loadWidget(
        tester,
        RecentTransactionsList(transactions: [createTransaction(amount: 400)]),
      );

      expect(find.text('- ${CurrencyFormatter.format(400)}'), findsOneWidget);

      expect(find.byIcon(Icons.restaurant), findsOneWidget);
    });

    testWidgets('Exibe data completa incluindo o ano', (tester) async {
      await loadWidget(
        tester,
        RecentTransactionsList(
          transactions: [createTransaction(date: DateTime(2026, 12, 18))],
        ),
      );

      expect(find.text('Alimentação • 18/12/2026'), findsOneWidget);
    });

    testWidgets('Posiciona valor abaixo da descrição em tela compacta', (
      tester,
    ) async {
      await loadWidget(
        tester,
        RecentTransactionsList(transactions: [createTransaction()]),
        width: 320,
      );

      final descriptionPosition = tester.getTopLeft(find.text('Supermercado'));

      final amountPosition = tester.getTopLeft(
        find.text('- ${CurrencyFormatter.format(150)}'),
      );

      expect(amountPosition.dy, greaterThan(descriptionPosition.dy));

      expect(tester.takeException(), isNull);
    });

    testWidgets('Posiciona valor à direita em tela ampla', (tester) async {
      await loadWidget(
        tester,
        RecentTransactionsList(transactions: [createTransaction()]),
        width: 1200,
      );

      final descriptionPosition = tester.getTopLeft(find.text('Supermercado'));

      final amountPosition = tester.getTopLeft(
        find.text('- ${CurrencyFormatter.format(150)}'),
      );

      expect(amountPosition.dx, greaterThan(descriptionPosition.dx));

      expect(tester.takeException(), isNull);
    });

    testWidgets('Suporta descrição longa e valor elevado no tema escuro', (
      tester,
    ) async {
      const description =
          'Pagamento referente à aquisição de '
          'equipamentos e materiais diversos '
          'para utilização profissional';

      await loadWidget(
        tester,
        RecentTransactionsList(
          transactions: [
            createTransaction(description: description, amount: 999999999.99),
          ],
        ),
        width: 320,
        brightness: Brightness.dark,
      );

      expect(find.text(description), findsOneWidget);

      expect(
        find.text('- ${CurrencyFormatter.format(999999999.99)}'),
        findsOneWidget,
      );

      final descriptionWidget = tester.widget<Text>(find.text(description));

      expect(descriptionWidget.maxLines, 2);

      expect(descriptionWidget.overflow, TextOverflow.ellipsis);

      expect(tester.takeException(), isNull);
    });
  });

  group('RecentTransactionsList - Identidade visual personalizada', () {
    testWidgets('Exibe ícone personalizado de academia', (tester) async {
      await loadWidget(
        tester,
        RecentTransactionsList(
          transactions: [
            createTransaction(
              category: 'Academia',
              categoryIcon: 'fitness_center',
              categoryColor: '#8B5CF6',
            ),
          ],
        ),
      );

      expect(find.byIcon(Icons.fitness_center), findsOneWidget);

      expect(
        tester.widget<Icon>(find.byIcon(Icons.fitness_center)).color,
        const Color(0xFF8B5CF6),
      );
    });

    testWidgets('Exibe ícone personalizado de receita', (tester) async {
      await loadWidget(
        tester,
        RecentTransactionsList(
          transactions: [
            createTransaction(
              category: 'Investimentos',
              categoryIcon: 'trending_up',
              categoryColor: '#14B8A6',
              type: TransactionType.income,
            ),
          ],
        ),
      );

      expect(find.byIcon(Icons.trending_up), findsOneWidget);

      expect(
        tester.widget<Icon>(find.byIcon(Icons.trending_up)).color,
        const Color(0xFF14B8A6),
      );
    });

    testWidgets('Utiliza ícone genérico para identificador desconhecido', (
      tester,
    ) async {
      await loadWidget(
        tester,
        RecentTransactionsList(
          transactions: [createTransaction(categoryIcon: 'icone_inexistente')],
        ),
      );

      expect(find.byIcon(Icons.category), findsOneWidget);
    });

    testWidgets('Utiliza cor cinza quando categoria está ausente', (
      tester,
    ) async {
      await loadWidget(
        tester,
        RecentTransactionsList(
          transactions: [
            RecentTransaction(
              id: 'unknown',
              description: 'Transação sem categoria',
              category: 'Categoria desconhecida',
              amount: 100,
              date: DateTime(2026, 12, 18),
              type: TransactionType.expense,
            ),
          ],
        ),
      );

      final icon = tester.widget<Icon>(find.byIcon(Icons.category));

      expect(icon.color, const Color(0xFF94A3B8));
    });

    testWidgets('Preserva sinal e cor financeira das receitas', (tester) async {
      await loadWidget(
        tester,
        RecentTransactionsList(
          transactions: [
            createTransaction(
              amount: 7500,
              categoryIcon: 'wallet',
              categoryColor: '#8B5CF6',
              type: TransactionType.income,
            ),
          ],
        ),
      );

      final amount = tester.widget<Text>(
        find.text('+ ${CurrencyFormatter.format(7500)}'),
      );

      expect(amount.style?.color, AppColors.income);

      expect(
        tester.widget<Icon>(find.byIcon(Icons.wallet)).color,
        const Color(0xFF8B5CF6),
      );
    });

    testWidgets('Preserva sinal e cor financeira das despesas', (tester) async {
      await loadWidget(
        tester,
        RecentTransactionsList(
          transactions: [
            createTransaction(
              amount: 400,
              categoryIcon: 'pets',
              categoryColor: '#10B981',
            ),
          ],
        ),
      );

      final amount = tester.widget<Text>(
        find.text('- ${CurrencyFormatter.format(400)}'),
      );

      expect(amount.style?.color, AppColors.expense);

      expect(
        tester.widget<Icon>(find.byIcon(Icons.pets)).color,
        const Color(0xFF10B981),
      );
    });

    testWidgets('Preserva identidade visual de categoria renomeada', (
      tester,
    ) async {
      await loadWidget(
        tester,
        RecentTransactionsList(
          transactions: [
            createTransaction(
              category: 'Minha categoria personalizada',
              categoryIcon: 'flight',
              categoryColor: '#F59E0B',
            ),
          ],
        ),
      );

      expect(
        find.text('Minha categoria personalizada • 18/12/2026'),
        findsOneWidget,
      );

      expect(
        tester.widget<Icon>(find.byIcon(Icons.flight)).color,
        const Color(0xFFF59E0B),
      );
    });

    testWidgets('Exibe identidade visual em tela compacta escura', (
      tester,
    ) async {
      await loadWidget(
        tester,
        RecentTransactionsList(
          transactions: [
            createTransaction(
              category: 'Tecnologia',
              categoryIcon: 'computer',
              categoryColor: '#6366F1',
            ),
          ],
        ),
        width: 320,
        brightness: Brightness.dark,
      );

      expect(find.byIcon(Icons.computer), findsOneWidget);

      expect(
        tester.widget<Icon>(find.byIcon(Icons.computer)).color,
        const Color(0xFF6366F1),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
