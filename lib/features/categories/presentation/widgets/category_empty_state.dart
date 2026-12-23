import 'package:flutter/material.dart';

class CategoryEmptyState extends StatelessWidget {
  final bool hasActiveFilters;
  final VoidCallback onClearFilters;
  final VoidCallback onCreate;

  const CategoryEmptyState({
    super.key,
    required this.hasActiveFilters,
    required this.onClearFilters,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  hasActiveFilters ? Icons.search_off : Icons.category_outlined,
                  size: 36,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                hasActiveFilters
                    ? 'Nenhuma categoria encontrada'
                    : 'Nenhuma categoria cadastrada',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hasActiveFilters
                    ? 'Tente alterar os filtros ou pesquisar '
                          'por outro nome.'
                    : 'Crie categorias para organizar suas '
                          'receitas e despesas.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: hasActiveFilters ? onClearFilters : onCreate,
                icon: Icon(
                  hasActiveFilters ? Icons.filter_alt_off_outlined : Icons.add,
                ),
                label: Text(
                  hasActiveFilters ? 'Limpar filtros' : 'Nova categoria',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
