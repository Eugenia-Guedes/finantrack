import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Minhas transações',
      description: 'Gerencie suas receitas e despesas.',
      icon: Icons.swap_horiz_rounded,
    );
  }
}
