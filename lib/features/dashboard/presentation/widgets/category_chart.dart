import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../domain/models/category_expense.dart';

class CategoryChart extends StatelessWidget {
  final List<CategoryExpense> categories;

  const CategoryChart({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final validCategories = categories
        .where((category) => category.amount.isFinite && category.amount > 0)
        .toList();

    validCategories.sort((a, b) => b.amount.compareTo(a.amount));

    final total = validCategories.fold<double>(
      0,
      (sum, category) => sum + category.amount,
    );

    final percentageFormatter = NumberFormat('0.#', 'pt_BR');

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Despesas por categoria', style: theme.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'Distribuição dos gastos mensais',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),

            if (total <= 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.pie_chart_outline,
                        size: 48,
                        color: theme.colorScheme.outline,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Nenhuma despesa registrada',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              SizedBox(
                height: 220,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        centerSpaceRadius: 65,
                        sectionsSpace: validCategories.length > 1 ? 2 : 0,
                        sections: validCategories.map((category) {
                          final percentage = category.amount / total * 100;

                          final color = Color(category.colorValue);

                          final textColor =
                              ThemeData.estimateBrightnessForColor(color) ==
                                  Brightness.dark
                              ? Colors.white
                              : Colors.black87;

                          return PieChartSectionData(
                            value: category.amount,
                            color: color,
                            radius: 34,
                            showTitle: percentage >= 8,
                            title: '${percentageFormatter.format(percentage)}%',
                            titleStyle: TextStyle(
                              color: textColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    SizedBox(
                      width: 112,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Total', style: theme.textTheme.bodySmall),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              CurrencyFormatter.format(total),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              ...validCategories.map((category) {
                final percentage = category.amount / total * 100;

                final color = Color(category.colorValue);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              category.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${percentageFormatter.format(percentage)}%',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: (percentage / 100)
                                    .clamp(0.0, 1.0)
                                    .toDouble(),
                                minHeight: 6,
                                backgroundColor: color.withValues(alpha: 0.12),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  color,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                CurrencyFormatter.format(category.amount),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
