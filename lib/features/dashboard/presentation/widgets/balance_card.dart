import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/models/financial_summary.dart';

class BalanceCard extends StatelessWidget {
  final FinancialSummary summary;

  const BalanceCard({super.key, required this.summary});

  String _formatSignedAmount(double amount) {
    if (amount > 0) {
      return '+ ${CurrencyFormatter.format(amount)}';
    }

    if (amount < 0) {
      return '- ${CurrencyFormatter.format(amount.abs())}';
    }

    return CurrencyFormatter.format(0);
  }

  String _getMonthlyMessage() {
    if (summary.totalIncome == 0 && summary.totalExpenses == 0) {
      return 'Nenhuma movimentação neste mês.';
    }

    if (summary.totalIncome <= 0) {
      return 'Nenhuma receita registrada neste mês.';
    }

    if (summary.monthlyBalance < 0) {
      return 'Suas despesas superaram as receitas.';
    }

    if (summary.monthlyBalance == 0) {
      return 'Suas receitas e despesas estão equilibradas.';
    }

    return 'Você gastou menos do que recebeu.';
  }

  @override
  Widget build(BuildContext context) {
    final isNegative = summary.balance < 0;

    final hasIncome = summary.totalIncome > 0;

    final gradientColors = isNegative
        ? const [Color(0xFF991B1B), Color(0xFFB91C1C)]
        : const [AppColors.primaryDark, AppColors.primary];

    final percentageFormatter = NumberFormat('0.0', 'pt_BR');

    final savingsRate = hasIncome
        ? '${percentageFormatter.format(summary.savingsRate)}%'
        : '—';

    final progress = hasIncome
        ? (summary.savingsRate / 100).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Saldo acumulado',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ),
              SizedBox(width: 12),
              Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white,
                size: 30,
              ),
            ],
          ),

          const SizedBox(height: 16),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.format(summary.balance),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 34,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Divider(color: Colors.white24),

          const SizedBox(height: 12),

          const Text(
            'Resultado do mês',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),

          const SizedBox(height: 6),

          Row(
            children: [
              Icon(
                summary.monthlyBalance > 0
                    ? Icons.trending_up
                    : summary.monthlyBalance < 0
                    ? Icons.trending_down
                    : Icons.trending_flat,
                color: Colors.white,
                size: 22,
              ),

              const SizedBox(width: 8),

              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _formatSignedAmount(summary.monthlyBalance),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Text(
            'Taxa de economia mensal',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),

          const SizedBox(height: 8),

          Text(
            savingsRate,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          if (hasIncome) ...[
            const SizedBox(height: 12),

            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ],

          const SizedBox(height: 12),

          Text(
            _getMonthlyMessage(),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
