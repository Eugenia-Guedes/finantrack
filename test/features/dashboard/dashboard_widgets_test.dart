import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/core/utils/currency_formatter.dart';
import 'package:finantrack/features/dashboard/data/dashboard_mock_data.dart';
import 'package:finantrack/features/dashboard/domain/models/financial_summary.dart';
import 'package:finantrack/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:finantrack/features/dashboard/presentation/widgets/financial_summary_card.dart';
import 'package:finantrack/features/dashboard/presentation/widgets/monthly_chart.dart';
import 'package:finantrack/features/dashboard/presentation/widgets/category_chart.dart';
import 'package:finantrack/features/dashboard/presentation/widgets/recent_transactions_list.dart';

void main() {
  Future<void> loadWidget(WidgetTester tester, Widget widget) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(padding: const EdgeInsets.all(16), child: widget),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('BalanceCard', () {
    testWidgets('Exibe saldo e taxa de economia', (tester) async {
      await loadWidget(
        tester,
        const BalanceCard(
          summary: FinancialSummary(totalIncome: 7500, totalExpenses: 2650),
        ),
      );

      expect(find.text('Saldo acumulado'), findsOneWidget);

      expect(find.text('Resultado do mês'), findsOneWidget);

      expect(find.text(CurrencyFormatter.format(4850)), findsOneWidget);

      expect(find.text('64,7%'), findsOneWidget);

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('Exibe saldo negativo corretamente', (tester) async {
      await loadWidget(
        tester,
        const BalanceCard(
          summary: FinancialSummary(totalIncome: 2000, totalExpenses: 3000),
        ),
      );

      expect(find.text(CurrencyFormatter.format(-1000)), findsOneWidget);

      final indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );

      expect(indicator.value, 0);
    });
  });

  group('FinancialSummaryCard', () {
    testWidgets('Exibe o cartão de receitas', (tester) async {
      await loadWidget(
        tester,
        const FinancialSummaryCard(
          title: 'Receitas',
          amount: 7500,
          icon: Icons.arrow_downward_rounded,
          color: Colors.green,
        ),
      );

      expect(find.text('Receitas'), findsOneWidget);

      expect(find.text(CurrencyFormatter.format(7500)), findsOneWidget);
    });

    testWidgets('Exibe o cartão de despesas', (tester) async {
      await loadWidget(
        tester,
        const FinancialSummaryCard(
          title: 'Despesas',
          amount: 2650,
          icon: Icons.arrow_upward_rounded,
          color: Colors.red,
        ),
      );

      expect(find.text('Despesas'), findsOneWidget);

      expect(find.text(CurrencyFormatter.format(2650)), findsOneWidget);
    });
  });

  group('MonthlyChart', () {
    testWidgets('Exibe o gráfico de evolução financeira', (tester) async {
      await loadWidget(
        tester,
        const MonthlyChart(monthlyBalances: DashboardMockData.monthlyBalances),
      );

      expect(find.text('Evolução financeira'), findsOneWidget);

      expect(find.text('Receitas'), findsOneWidget);
      expect(find.text('Despesas'), findsOneWidget);
    });
  });

  group('CategoryChart', () {
    testWidgets('Exibe as categorias de despesas', (tester) async {
      await loadWidget(
        tester,
        const CategoryChart(categories: DashboardMockData.categoryExpenses),
      );

      expect(find.text('Despesas por categoria'), findsOneWidget);

      expect(find.text('Moradia'), findsOneWidget);
      expect(find.text('Alimentação'), findsOneWidget);
      expect(find.text('Transporte'), findsOneWidget);
      expect(find.text('Outros'), findsOneWidget);
    });

    testWidgets('Exibe mensagem quando não existem despesas', (tester) async {
      await loadWidget(tester, const CategoryChart(categories: []));

      expect(find.text('Nenhuma despesa registrada'), findsOneWidget);
    });
  });

  group('RecentTransactionsList', () {
    testWidgets('Exibe as transações recentes', (tester) async {
      await loadWidget(
        tester,
        RecentTransactionsList(
          transactions: DashboardMockData.recentTransactions,
        ),
      );

      expect(find.text('Últimas transações'), findsOneWidget);

      expect(find.text('Salário'), findsOneWidget);
      expect(find.text('Supermercado'), findsOneWidget);
      expect(find.text('Combustível'), findsOneWidget);
      expect(find.text('Internet'), findsOneWidget);
      expect(find.text('Restaurante'), findsOneWidget);

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget.key is ValueKey<String> &&
              (widget.key as ValueKey<String>).value.startsWith(
                'recent-transaction-',
              ),
        ),
        findsNWidgets(5),
      );
    });

    testWidgets('Exibe mensagem quando não existem transações', (tester) async {
      await loadWidget(tester, const RecentTransactionsList(transactions: []));

      expect(find.text('Nenhuma transação registrada'), findsOneWidget);
    });
  });
}
