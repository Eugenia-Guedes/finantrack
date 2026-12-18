import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../categories/presentation/providers/category_provider.dart';
import '../../domain/models/transaction_type.dart';
import '../providers/transaction_filter_provider.dart';

class TransactionFilters extends ConsumerStatefulWidget {
  const TransactionFilters({super.key});

  @override
  ConsumerState<TransactionFilters> createState() => _TransactionFiltersState();
}

class _TransactionFiltersState extends ConsumerState<TransactionFilters> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController(
      text: ref.read(transactionFilterProvider).search,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _selectDateRange() async {
    final filter = ref.read(transactionFilterProvider);

    final notifier = ref.read(transactionFilterProvider.notifier);

    final result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      initialDateRange: filter.startDate != null && filter.endDate != null
          ? DateTimeRange(start: filter.startDate!, end: filter.endDate!)
          : null,
      helpText: 'Selecione o período',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
      saveText: 'Aplicar',
    );

    if (!mounted || result == null) {
      return;
    }

    notifier.setDateRange(result.start, result.end);
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(transactionFilterProvider);

    final notifier = ref.read(transactionFilterProvider.notifier);

    final categories = ref.watch(visibleCategoriesProvider);

    ref.listen(transactionFilterProvider, (previous, next) {
      if (_searchController.text != next.search) {
        _searchController.value = TextEditingValue(
          text: next.search,
          selection: TextSelection.collapsed(offset: next.search.length),
        );
      }
    });

    final dateFormatter = DateFormat('dd/MM/yyyy');

    final dateLabel = filter.startDate != null && filter.endDate != null
        ? '${dateFormatter.format(filter.startDate!)}'
              ' - '
              '${dateFormatter.format(filter.endDate!)}'
        : 'Selecionar período';

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchController,
              onChanged: notifier.setSearch,
              decoration: InputDecoration(
                hintText: 'Pesquisar transações...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: filter.search.isNotEmpty
                    ? IconButton(
                        tooltip: 'Limpar pesquisa',
                        onPressed: () {
                          _searchController.clear();
                          notifier.setSearch('');
                        },
                        icon: const Icon(Icons.close),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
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
                  selected: filter.type == TransactionType.income,
                  onSelected: (_) {
                    notifier.setType(TransactionType.income);
                  },
                ),
                ChoiceChip(
                  label: const Text('Despesas'),
                  selected: filter.type == TransactionType.expense,
                  onSelected: (_) {
                    notifier.setType(TransactionType.expense);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            categories.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, stackTrace) => TextButton.icon(
                onPressed: () {
                  ref.invalidate(categoriesProvider);
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Recarregar categorias'),
              ),
              data: (items) {
                final available = items
                    .where(
                      (category) =>
                          filter.type == null || category.type == filter.type,
                    )
                    .toList();

                final selected =
                    available.any(
                      (category) => category.id == filter.categoryId,
                    )
                    ? filter.categoryId
                    : null;

                return DropdownButtonFormField<String>(
                  key: ValueKey(selected),
                  initialValue: selected,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Categoria',
                    prefixIcon: const Icon(Icons.category_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text('Todas as categorias'),
                    ),
                    ...available.map(
                      (category) => DropdownMenuItem(
                        value: category.id,
                        child: Text(
                          category.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: notifier.setCategory,
                );
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: _selectDateRange,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(dateLabel),
                ),
                if (filter.startDate != null || filter.endDate != null)
                  IconButton(
                    tooltip: 'Limpar período',
                    onPressed: notifier.clearDateRange,
                    icon: const Icon(Icons.close),
                  ),
                if (filter.hasActiveFilters)
                  TextButton.icon(
                    onPressed: notifier.clearFilters,
                    icon: const Icon(Icons.filter_alt_off),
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
