import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../transactions/domain/models/transaction_type.dart';
import '../providers/category_filter_provider.dart';

class CategoryFilterBar extends ConsumerStatefulWidget {
  const CategoryFilterBar({super.key});

  @override
  ConsumerState<CategoryFilterBar> createState() => _CategoryFilterBarState();
}

class _CategoryFilterBarState extends ConsumerState<CategoryFilterBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController(
      text: ref.read(categoryFilterProvider).search,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(categoryFilterProvider);

    final notifier = ref.read(categoryFilterProvider.notifier);

    ref.listen(categoryFilterProvider.select((value) => value.search), (
      previous,
      next,
    ) {
      if (_searchController.text != next) {
        _searchController.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
    });

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const ValueKey('category-search-field'),
              controller: _searchController,
              onChanged: notifier.setSearch,
              decoration: InputDecoration(
                hintText: 'Pesquisar categorias...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: filter.search.isNotEmpty
                    ? IconButton(
                        tooltip: 'Limpar pesquisa',
                        onPressed: () {
                          notifier.setSearch('');
                        },
                        icon: const Icon(Icons.close),
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('Todas'),
                  selected: filter.type == null,
                  onSelected: (_) {
                    notifier.setType(null);
                  },
                ),
                ChoiceChip(
                  label: const Text('Receitas'),
                  avatar: const Icon(Icons.trending_up, size: 18),
                  selected: filter.type == TransactionType.income,
                  onSelected: (_) {
                    notifier.setType(TransactionType.income);
                  },
                ),
                ChoiceChip(
                  label: const Text('Despesas'),
                  avatar: const Icon(Icons.trending_down, size: 18),
                  selected: filter.type == TransactionType.expense,
                  onSelected: (_) {
                    notifier.setType(TransactionType.expense);
                  },
                ),
                if (filter.hasActiveFilters)
                  TextButton.icon(
                    onPressed: notifier.clearFilters,
                    icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                    label: const Text('Limpar filtros'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
