import 'package:flutter/material.dart';

class TransactionEmptyState extends StatelessWidget {
  final bool hasFilters;
  final VoidCallback? onCreate;
  final VoidCallback? onClearFilters;

  const TransactionEmptyState({
    super.key,
    this.hasFilters = false,
    this.onCreate,
    this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final title = hasFilters
        ? 'Nenhuma transação encontrada'
        : 'Nenhuma transação cadastrada';

    final description = hasFilters
        ? 'Tente alterar ou limpar os filtros '
              'para encontrar suas transações.'
        : 'Comece a organizar suas finanças '
              'registrando sua primeira receita ou despesa.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasFilters
                    ? Icons.search_off_rounded
                    : Icons.receipt_long_outlined,
                size: 42,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Text(
                description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (hasFilters && onClearFilters != null)
              OutlinedButton.icon(
                onPressed: onClearFilters,
                icon: const Icon(Icons.filter_alt_off),
                label: const Text('Limpar filtros'),
              )
            else if (!hasFilters && onCreate != null)
              FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add),
                label: const Text('Nova transação'),
              ),
          ],
        ),
      ),
    );
  }
}
