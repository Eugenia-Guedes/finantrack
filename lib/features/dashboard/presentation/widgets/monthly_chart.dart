import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../domain/models/monthly_balance.dart';
import '../../domain/services/chart_scale_calculator.dart';

class MonthlyChart extends StatelessWidget {
  final List<MonthlyBalance> monthlyBalances;

  const MonthlyChart({super.key, required this.monthlyBalances});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final values = monthlyBalances.expand<double>(
      (item) => [item.income, item.expenses],
    );

    final scale = ChartScaleCalculator.calculate(values);

    final hasMovements = monthlyBalances.any(
      (item) => item.income > 0 || item.expenses > 0,
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Evolução financeira', style: theme.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'Receitas e despesas dos últimos meses',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 24),

            if (!hasMovements)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Center(
                  child: Text(
                    'Nenhuma movimentação no período.',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),

            if (monthlyBalances.isNotEmpty)
              LayoutBuilder(
                builder: (context, constraints) {
                  final barWidth = constraints.maxWidth < 350 ? 7.0 : 10.0;

                  return SizedBox(
                    height: 230,
                    child: BarChart(
                      BarChartData(
                        minY: 0,
                        maxY: scale.maxY,
                        alignment: BarChartAlignment.spaceAround,

                        barGroups: List.generate(monthlyBalances.length, (
                          index,
                        ) {
                          final item = monthlyBalances[index];

                          return BarChartGroupData(
                            x: index,
                            barsSpace: 4,
                            barRods: [
                              BarChartRodData(
                                toY: item.income,
                                color: AppColors.income,
                                width: barWidth,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                              BarChartRodData(
                                toY: item.expenses,
                                color: AppColors.expense,
                                width: barWidth,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                            ],
                          );
                        }),

                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: scale.interval,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: theme.dividerColor,
                              strokeWidth: 0.5,
                            );
                          },
                        ),

                        borderData: FlBorderData(show: false),

                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 54,
                              interval: scale.interval,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  ChartScaleCalculator.formatAxisValue(value),
                                  style: theme.textTheme.bodySmall,
                                );
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();

                                if (value != index.toDouble() ||
                                    index < 0 ||
                                    index >= monthlyBalances.length) {
                                  return const SizedBox.shrink();
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    monthlyBalances[index].month,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        barTouchData: BarTouchData(
                          enabled: hasMovements,
                          touchTooltipData: BarTouchTooltipData(
                            fitInsideHorizontally: true,
                            fitInsideVertically: true,
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              final label = rodIndex == 0
                                  ? 'Receitas'
                                  : 'Despesas';

                              return BarTooltipItem(
                                '$label\n'
                                '${CurrencyFormatter.format(rod.toY)}',
                                const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),

            const SizedBox(height: 20),

            const Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 24,
                runSpacing: 8,
                children: [
                  _ChartLegend(label: 'Receitas', color: AppColors.income),
                  _ChartLegend(label: 'Despesas', color: AppColors.expense),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  final String label;
  final Color color;

  const _ChartLegend({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }
}
