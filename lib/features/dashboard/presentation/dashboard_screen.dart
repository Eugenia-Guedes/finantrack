import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:finantrack/core/theme/app_colors.dart';
import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';
import 'package:finantrack/features/transactions/data/repositories/transaction_error_mapper.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_provider.dart';

import 'providers/dashboard_provider.dart';
import 'widgets/balance_card.dart';
import 'widgets/financial_summary_card.dart';
import 'widgets/monthly_chart.dart';
import 'widgets/category_chart.dart';
import 'widgets/recent_transactions_list.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  void _refresh(WidgetRef ref) {
    ref.invalidate(transactionsProvider);
    ref.invalidate(categoriesProvider);
    ref.invalidate(dashboardReferenceDateProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardDataProvider);
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;
        final isMobile = constraints.maxWidth < 600;

        return RefreshIndicator(
          onRefresh: () async {
            _refresh(ref);

            try {
              await Future.wait<void>([
                ref.read(transactionsProvider.future).then<void>((_) {}),
                ref.read(categoriesProvider.future).then<void>((_) {}),
              ]);
            } catch (_) {
              // O erro será apresentado pelo dashboard.
            }
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1400),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Visão geral',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Atualizar dashboard',
                          onPressed: () => _refresh(ref),
                          icon: const Icon(Icons.refresh),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Acompanhe sua saúde financeira',
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 12),
                    const Chip(
                      avatar: Icon(Icons.calendar_today_outlined, size: 16),
                      label: Text('Resumo do mês atual'),
                    ),
                    const SizedBox(height: 24),
                    dashboard.when(
                      skipLoadingOnRefresh: false,
                      skipLoadingOnReload: false,
                      loading: () => const Padding(
                        padding: EdgeInsets.all(48),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (error, stackTrace) => Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 48,
                                color: theme.colorScheme.error,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                TransactionErrorMapper.map(error),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              OutlinedButton.icon(
                                onPressed: () => _refresh(ref),
                                icon: const Icon(Icons.refresh),
                                label: const Text('Tentar novamente'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      data: (data) {
                        final summary = data.summary;

                        final balanceCard = BalanceCard(summary: summary);

                        final incomeCard = FinancialSummaryCard(
                          title: 'Receitas do mês',
                          amount: summary.totalIncome,
                          icon: Icons.arrow_downward_rounded,
                          color: AppColors.income,
                        );

                        final expenseCard = FinancialSummaryCard(
                          title: 'Despesas do mês',
                          amount: summary.totalExpenses,
                          icon: Icons.arrow_upward_rounded,
                          color: AppColors.expense,
                        );

                        final monthlyChart = MonthlyChart(
                          monthlyBalances: data.monthlyBalances,
                        );

                        final categoryChart = data.categoryExpenses.isEmpty
                            ? const _EmptyDashboardCard(
                                title: 'Despesas por categoria',
                                description:
                                    'Nenhuma despesa registrada neste mês.',
                                icon: Icons.pie_chart_outline,
                              )
                            : CategoryChart(categories: data.categoryExpenses);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Saldo acumulado e resumo mensal',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),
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
                              if (constraints.maxWidth < 600)
                                Column(
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      child: incomeCard,
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      child: expenseCard,
                                    ),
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
                            if (data.recentTransactions.isEmpty)
                              const _EmptyDashboardCard(
                                title: 'Transações recentes',
                                description:
                                    'Suas movimentações aparecerão aqui.',
                                icon: Icons.receipt_long_outlined,
                              )
                            else
                              RecentTransactionsList(
                                transactions: data.recentTransactions,
                              ),
                          ],
                        );
                      },
                    ),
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
          ),
        );
      },
    );
  }
}

class _EmptyDashboardCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const _EmptyDashboardCard({
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: double.infinity,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                title,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Icon(icon, size: 48, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
