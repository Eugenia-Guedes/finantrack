import 'package:flutter/material.dart';

import '../../../shared/widgets/placeholder_screen.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Minhas metas',
      description: 'Planeje e conquiste seus objetivos financeiros.',
      icon: Icons.flag_outlined,
    );
  }
}
