import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Meus orçamentos',
      description: 'Defina limites e controle seus gastos mensais.',
      icon: Icons.account_balance_wallet_outlined,
    );
  }
}
