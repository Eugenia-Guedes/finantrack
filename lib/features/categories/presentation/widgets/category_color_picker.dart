import 'package:flutter/material.dart';

import '../utils/category_catalog.dart';

class CategoryColorPicker extends StatelessWidget {
  final String selectedColor;
  final ValueChanged<String> onChanged;
  final bool enabled;

  const CategoryColorPicker({
    super.key,
    required this.selectedColor,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final normalizedColor = selectedColor.trim().toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selecione uma cor',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Selecionada: '
          '${CategoryCatalog.colorLabel(selectedColor)}',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in CategoryCatalog.colors)
              _ColorTile(
                option: option,
                selected: option.hex == normalizedColor,
                onTap: enabled ? () => onChanged(option.hex) : null,
              ),
          ],
        ),
      ],
    );
  }
}

class _ColorTile extends StatelessWidget {
  final CategoryColorOption option;
  final bool selected;
  final VoidCallback? onTap;

  const _ColorTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final color = CategoryCatalog.colorFor(option.hex);

    final brightness = ThemeData.estimateBrightnessForColor(color);

    final checkColor = brightness == Brightness.dark
        ? Colors.white
        : Colors.black;

    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      label: option.label,
      child: Tooltip(
        message: option.label,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('category-color-${option.hex}'),
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? theme.colorScheme.onSurface
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: selected
                    ? Icon(Icons.check, color: checkColor, size: 22)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
