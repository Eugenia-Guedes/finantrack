import 'package:flutter/material.dart';

class CategoryIconOption {
  final String id;
  final String label;
  final IconData icon;

  const CategoryIconOption({
    required this.id,
    required this.label,
    required this.icon,
  });
}

class CategoryColorOption {
  final String hex;
  final String label;

  const CategoryColorOption({required this.hex, required this.label});
}

class CategoryCatalog {
  CategoryCatalog._();

  static const String defaultIcon = 'category';
  static const String defaultColor = '#059669';

  static const List<CategoryIconOption> icons = [
    CategoryIconOption(
      id: 'category',
      label: 'Categoria',
      icon: Icons.category,
    ),
    CategoryIconOption(id: 'wallet', label: 'Carteira', icon: Icons.wallet),
    CategoryIconOption(id: 'work', label: 'Trabalho', icon: Icons.work),
    CategoryIconOption(
      id: 'trending_up',
      label: 'Investimentos',
      icon: Icons.trending_up,
    ),
    CategoryIconOption(
      id: 'shopping_bag',
      label: 'Sacola',
      icon: Icons.shopping_bag,
    ),
    CategoryIconOption(
      id: 'card_giftcard',
      label: 'Presentes',
      icon: Icons.card_giftcard,
    ),
    CategoryIconOption(
      id: 'add_circle',
      label: 'Receitas',
      icon: Icons.add_circle,
    ),
    CategoryIconOption(
      id: 'remove_circle',
      label: 'Despesas',
      icon: Icons.remove_circle,
    ),
    CategoryIconOption(id: 'home', label: 'Moradia', icon: Icons.home),
    CategoryIconOption(
      id: 'restaurant',
      label: 'Alimentação',
      icon: Icons.restaurant,
    ),
    CategoryIconOption(
      id: 'directions_car',
      label: 'Transporte',
      icon: Icons.directions_car,
    ),
    CategoryIconOption(id: 'favorite', label: 'Saúde', icon: Icons.favorite),
    CategoryIconOption(id: 'school', label: 'Educação', icon: Icons.school),
    CategoryIconOption(
      id: 'sports_esports',
      label: 'Jogos',
      icon: Icons.sports_esports,
    ),
    CategoryIconOption(
      id: 'shopping_cart',
      label: 'Compras',
      icon: Icons.shopping_cart,
    ),
    CategoryIconOption(
      id: 'subscriptions',
      label: 'Assinaturas',
      icon: Icons.subscriptions,
    ),
    CategoryIconOption(
      id: 'receipt_long',
      label: 'Contas',
      icon: Icons.receipt_long,
    ),
    CategoryIconOption(
      id: 'account_balance',
      label: 'Banco e impostos',
      icon: Icons.account_balance,
    ),
    CategoryIconOption(id: 'flight', label: 'Viagens', icon: Icons.flight),
    CategoryIconOption(
      id: 'fitness_center',
      label: 'Academia',
      icon: Icons.fitness_center,
    ),
    CategoryIconOption(
      id: 'sports_soccer',
      label: 'Esportes',
      icon: Icons.sports_soccer,
    ),
    CategoryIconOption(id: 'pets', label: 'Animais', icon: Icons.pets),
    CategoryIconOption(
      id: 'local_hospital',
      label: 'Hospital',
      icon: Icons.local_hospital,
    ),
    CategoryIconOption(
      id: 'medication',
      label: 'Medicamentos',
      icon: Icons.medication,
    ),
    CategoryIconOption(
      id: 'local_gas_station',
      label: 'Combustível',
      icon: Icons.local_gas_station,
    ),
    CategoryIconOption(
      id: 'directions_bus',
      label: 'Ônibus',
      icon: Icons.directions_bus,
    ),
    CategoryIconOption(
      id: 'two_wheeler',
      label: 'Motocicleta',
      icon: Icons.two_wheeler,
    ),
    CategoryIconOption(id: 'wifi', label: 'Internet', icon: Icons.wifi),
    CategoryIconOption(
      id: 'phone_android',
      label: 'Telefone',
      icon: Icons.phone_android,
    ),
    CategoryIconOption(id: 'bolt', label: 'Energia', icon: Icons.bolt),
    CategoryIconOption(id: 'water_drop', label: 'Água', icon: Icons.water_drop),
    CategoryIconOption(
      id: 'checkroom',
      label: 'Vestuário',
      icon: Icons.checkroom,
    ),
    CategoryIconOption(
      id: 'child_care',
      label: 'Filhos',
      icon: Icons.child_care,
    ),
    CategoryIconOption(
      id: 'family_restroom',
      label: 'Família',
      icon: Icons.family_restroom,
    ),
    CategoryIconOption(id: 'movie', label: 'Cinema', icon: Icons.movie),
    CategoryIconOption(
      id: 'music_note',
      label: 'Música',
      icon: Icons.music_note,
    ),
    CategoryIconOption(id: 'coffee', label: 'Café', icon: Icons.coffee),
    CategoryIconOption(
      id: 'local_pizza',
      label: 'Lanches',
      icon: Icons.local_pizza,
    ),
    CategoryIconOption(
      id: 'computer',
      label: 'Tecnologia',
      icon: Icons.computer,
    ),
    CategoryIconOption(id: 'build', label: 'Manutenção', icon: Icons.build),
    CategoryIconOption(id: 'savings', label: 'Economias', icon: Icons.savings),
    CategoryIconOption(
      id: 'credit_card',
      label: 'Cartão',
      icon: Icons.credit_card,
    ),
    CategoryIconOption(
      id: 'payments',
      label: 'Pagamentos',
      icon: Icons.payments,
    ),
    CategoryIconOption(id: 'business', label: 'Empresa', icon: Icons.business),
    CategoryIconOption(
      id: 'volunteer_activism',
      label: 'Doações',
      icon: Icons.volunteer_activism,
    ),
    CategoryIconOption(id: 'flag', label: 'Metas', icon: Icons.flag),
    CategoryIconOption(id: 'star', label: 'Favoritos', icon: Icons.star),
    CategoryIconOption(
      id: 'more_horiz',
      label: 'Outros',
      icon: Icons.more_horiz,
    ),
  ];

  static const List<CategoryColorOption> colors = [
    CategoryColorOption(hex: '#059669', label: 'Esmeralda'),
    CategoryColorOption(hex: '#10B981', label: 'Verde'),
    CategoryColorOption(hex: '#22C55E', label: 'Verde vivo'),
    CategoryColorOption(hex: '#84CC16', label: 'Lima'),
    CategoryColorOption(hex: '#14B8A6', label: 'Turquesa'),
    CategoryColorOption(hex: '#06B6D4', label: 'Ciano'),
    CategoryColorOption(hex: '#0EA5E9', label: 'Azul celeste'),
    CategoryColorOption(hex: '#3B82F6', label: 'Azul'),
    CategoryColorOption(hex: '#6366F1', label: 'Índigo'),
    CategoryColorOption(hex: '#8B5CF6', label: 'Violeta'),
    CategoryColorOption(hex: '#A855F7', label: 'Roxo'),
    CategoryColorOption(hex: '#D946EF', label: 'Magenta'),
    CategoryColorOption(hex: '#EC4899', label: 'Rosa'),
    CategoryColorOption(hex: '#F43F5E', label: 'Rosé'),
    CategoryColorOption(hex: '#EF4444', label: 'Vermelho'),
    CategoryColorOption(hex: '#F97316', label: 'Laranja'),
    CategoryColorOption(hex: '#F59E0B', label: 'Âmbar'),
    CategoryColorOption(hex: '#EAB308', label: 'Amarelo'),
    CategoryColorOption(hex: '#92400E', label: 'Marrom'),
    CategoryColorOption(hex: '#64748B', label: 'Cinza'),
    CategoryColorOption(hex: '#94A3B8', label: 'Cinza claro'),
    CategoryColorOption(hex: '#475569', label: 'Cinza escuro'),
    CategoryColorOption(hex: '#334155', label: 'Ardósia'),
    CategoryColorOption(hex: '#0F172A', label: 'Azul profundo'),
  ];

  static IconData iconFor(String id) {
    final normalized = id.trim().toLowerCase();

    for (final option in icons) {
      if (option.id == normalized) {
        return option.icon;
      }
    }

    return Icons.category;
  }

  static String iconLabel(String id) {
    final normalized = id.trim().toLowerCase();

    for (final option in icons) {
      if (option.id == normalized) {
        return option.label;
      }
    }

    return 'Categoria';
  }

  static Color colorFor(String hex) {
    final normalized = hex.trim();

    if (!RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(normalized)) {
      return const Color(0xFF059669);
    }

    final value = int.parse(normalized.substring(1), radix: 16);

    return Color(0xFF000000 | value);
  }

  static String colorLabel(String hex) {
    final normalized = hex.trim().toUpperCase();

    for (final option in colors) {
      if (option.hex == normalized) {
        return option.label;
      }
    }

    return 'Cor personalizada';
  }

  static bool containsIcon(String id) {
    final normalized = id.trim().toLowerCase();

    return icons.any((option) => option.id == normalized);
  }

  static bool containsColor(String hex) {
    final normalized = hex.trim().toUpperCase();

    return colors.any((option) => option.hex == normalized);
  }
}
