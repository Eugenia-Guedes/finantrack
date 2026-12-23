import 'package:flutter/material.dart';

import '../utils/category_catalog.dart';

class CategoryAvatar extends StatelessWidget {
  final String icon;
  final String color;
  final double size;

  const CategoryAvatar({
    super.key,
    required this.icon,
    required this.color,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final categoryColor = CategoryCatalog.colorFor(color);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: categoryColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      alignment: Alignment.center,
      child: Icon(
        CategoryCatalog.iconFor(icon),
        color: categoryColor,
        size: size * 0.52,
      ),
    );
  }
}
