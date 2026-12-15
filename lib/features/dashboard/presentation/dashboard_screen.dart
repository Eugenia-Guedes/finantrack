import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import 'providers/dashboard_provider.dart';
import 'widgets/balance_card.dart';
import 'widgets/financial_summary_card.dart';
import 'widgets/monthly_chart.dart';
import 'widgets/category_chart.dart';
import 'widgets/recent_transactions_list.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(financialSummaryProvider);

    final monthlyBalances = ref.watch(monthlyBalancesProvider);

    final categories = ref.watch(categoryExpensesProvider);

    final transactions = ref.watch(recentTransactionsProvider);

    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;
        final isMobile = constraints.maxWidth < 600;

        final balanceCard = BalanceCard(summary: summary);

        final incomeCard = FinancialSummaryCard(
          title: 'Receitas',
          amount: summary.totalIncome,
          icon: Icons.arrow_downward_rounded,
          color: AppColors.income,
        );

        final expenseCard = FinancialSummaryCard(
          title: 'Despesas',
          amount: summary.totalExpenses,
          icon: Icons.arrow_upward_rounded,
          color: AppColors.expense,
        );

        final monthlyChart = MonthlyChart(monthlyBalances: monthlyBalances);

        final categoryChart = CategoryChart(categories: categories);

        return SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Visão geral',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Acompanhe sua saúde financeira',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  const Chip(
                    avatar: Icon(Icons.info_outline, size: 16),
                    label: Text('Dados demonstrativos'),
                  ),
                  const SizedBox(height: 24),

                  // Resumo financeiro
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: balanceCard),
                        const SizedBox(width: 16),
                        Expanded(child: incomeCard),
                        const SizedBox(width: 16),
                        Expanded(child: expenseCard),
                      ],
                    )
                  else ...[
                    balanceCard,
                    const SizedBox(height: 16),
                    if (constraints.maxWidth < 360)
                      Column(
                        children: [
                          SizedBox(width: double.infinity, child: incomeCard),
                          const SizedBox(height: 12),
                          SizedBox(width: double.infinity, child: expenseCard),
                        ],
                      )
                    else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: incomeCard),
                          const SizedBox(width: 12),
                          Expanded(child: expenseCard),
                        ],
                      ),
                  ],

                  const SizedBox(height: 24),

                  // Gráficos financeiros
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: monthlyChart),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: categoryChart),
                      ],
                    )
                  else ...[
                    monthlyChart,
                    const SizedBox(height: 16),
                    categoryChart,
                  ],

                  const SizedBox(height: 24),

                  // Transações recentes
                  RecentTransactionsList(transactions: transactions),

                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      'FinanTrack • Controle financeiro pessoal',
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
