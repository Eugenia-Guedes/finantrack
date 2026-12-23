import 'package:flutter/material.dart';

import '../utils/category_catalog.dart';

class CategoryIconPicker extends StatelessWidget {
  final String selectedIcon;
  final String selectedColor;
  final ValueChanged<String> onChanged;
  final bool enabled;

  const CategoryIconPicker({
    super.key,
    required this.selectedIcon,
    required this.selectedColor,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final color = CategoryCatalog.colorFor(selectedColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selecione um ícone',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Selecionado: '
          '${CategoryCatalog.iconLabel(selectedIcon)}',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in CategoryCatalog.icons)
              _IconTile(
                option: option,
                selected: option.id == selectedIcon,
                color: color,
                onTap: enabled ? () => onChanged(option.id) : null,
              ),
          ],
        ),
      ],
    );
  }
}

class _IconTile extends StatelessWidget {
  final CategoryIconOption option;
  final bool selected;
  final Color color;
  final VoidCallback? onTap;

  const _IconTile({
    required this.option,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: option.label,
      child: Tooltip(
        message: option.label,
        child: Material(
          color: selected
              ? color.withValues(alpha: 0.14)
              : theme.colorScheme.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: selected ? color : Colors.transparent,
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('category-icon-${option.id}'),
            onTap: onTap,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                option.icon,
                size: 24,
                color: selected ? color : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
