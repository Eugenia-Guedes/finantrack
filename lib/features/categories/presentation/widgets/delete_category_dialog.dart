import 'package:flutter/material.dart';

import '../../domain/models/financial_category.dart';
import 'category_avatar.dart';

class DeleteCategoryDialog extends StatelessWidget {
  final FinancialCategory category;

  const DeleteCategoryDialog({super.key, required this.category});

  static Future<bool> show(
    BuildContext context,
    FinancialCategory category,
  ) async {
    if (category.isDefault) {
      return false;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => DeleteCategoryDialog(category: category),
    );

    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      icon: Icon(
        Icons.delete_outline,
        color: theme.colorScheme.error,
        size: 36,
      ),
      title: const Text('Excluir categoria?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Você está prestes a excluir a seguinte '
              'categoria:',
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CategoryAvatar(icon: category.icon, color: category.color),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(category.type.label),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Esta ação não poderá ser desfeita.',
              style: TextStyle(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Categorias vinculadas a transações, '
              'orçamentos ou recorrências não '
              'podem ser excluídas.',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(false);
          },
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const ValueKey('confirm-delete-category-button'),
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          onPressed: category.isDefault
              ? null
              : () {
                  Navigator.of(context).pop(true);
                },
          child: const Text('Excluir'),
        ),
      ],
    );
  }
}
