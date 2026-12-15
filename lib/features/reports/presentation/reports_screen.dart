import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Relatórios financeiros',
      description: 'Acompanhe seus resultados e indicadores.',
      icon: Icons.pie_chart_outline,
    );
  }
}
