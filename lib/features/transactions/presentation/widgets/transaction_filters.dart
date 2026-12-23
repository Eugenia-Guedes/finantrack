import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../categories/presentation/providers/category_provider.dart';
import '../../domain/models/transaction_period.dart';
import '../../domain/models/transaction_sort_order.dart';
import '../../domain/models/transaction_type.dart';
import '../../domain/utils/transaction_validators.dart';
import '../providers/transaction_filter_provider.dart';

class TransactionFilters extends ConsumerStatefulWidget {
  const TransactionFilters({super.key});

  @override
  ConsumerState<TransactionFilters> createState() => _TransactionFiltersState();
}

class _TransactionFiltersState extends ConsumerState<TransactionFilters> {
  late final TextEditingController _searchController;

  late final TextEditingController _minController;

  late final TextEditingController _maxController;

  String? _amountError;

  bool _advancedExpanded = false;

  int _sessionVersion = 0;

  int _periodFieldVersion = 0;

  @override
  void initState() {
    super.initState();

    final filter = ref.read(transactionFilterProvider);

    _searchController = TextEditingController(text: filter.search);

    _minController = TextEditingController(
      text: _formatAmount(filter.minAmountInCents),
    );

    _maxController = TextEditingController(
      text: _formatAmount(filter.maxAmountInCents),
    );
  }

  String _formatAmount(int? cents) {
    if (cents == null) {
      return '';
    }

    return TransactionValidators.formatAmountForInput(cents);
  }

  void _syncController(TextEditingController controller, String value) {
    if (controller.text == value) {
      return;
    }

    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _minController.dispose();
    _maxController.dispose();

    super.dispose();
  }

  Future<void> _selectDateRange() async {
    final filter = ref.read(transactionFilterProvider);

    final sessionVersion = _sessionVersion;

    final userId = ref.read(currentUserProvider)?.id;

    if (userId == null) {
      return;
    }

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

    if (!mounted) {
      return;
    }

    setState(() {
      _periodFieldVersion++;
    });

    if (result == null ||
        sessionVersion != _sessionVersion ||
        ref.read(currentUserProvider)?.id != userId) {
      return;
    }

    ref
        .read(transactionFilterProvider.notifier)
        .setDateRange(result.start, result.end);
  }

  int? _parseAmount(String text) {
    final value = text.trim();

    if (value.isEmpty) {
      return null;
    }

    if (RegExp(r'^0+(?:,0{1,2})?$').hasMatch(value)) {
      return 0;
    }

    final cents = TransactionValidators.parseAmountToCents(value);

    if (cents == null) {
      throw ArgumentError('Informe um valor monetário válido.');
    }

    return cents;
  }

  void _applyAmountRange() {
    try {
      final minimum = _parseAmount(_minController.text);

      final maximum = _parseAmount(_maxController.text);

      ref
          .read(transactionFilterProvider.notifier)
          .setAmountRange(minimum, maximum);

      setState(() {
        _amountError = null;
      });

      FocusScope.of(context).unfocus();
    } on ArgumentError catch (error) {
      setState(() {
        _amountError = error.message.toString();
      });
    }
  }

  void _clearAmountRange() {
    _minController.clear();
    _maxController.clear();

    ref.read(transactionFilterProvider.notifier).clearAmountRange();

    setState(() {
      _amountError = null;
    });
  }

  void _clearFilters() {
    _searchController.clear();
    _minController.clear();
    _maxController.clear();

    ref.read(transactionFilterProvider.notifier).clearFilters();

    setState(() {
      _amountError = null;
    });
  }

  InputDecoration _decoration(String label, {IconData? icon, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  Widget _buildAmountFields() {
    final minimum = TextField(
      key: const ValueKey('transaction-min-amount'),
      controller: _minController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: _decoration('Valor mínimo (R\$)', hint: '0,00'),
      onSubmitted: (_) => _applyAmountRange(),
    );

    final maximum = TextField(
      key: const ValueKey('transaction-max-amount'),
      controller: _maxController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: _decoration('Valor máximo (R\$)', hint: 'Sem limite'),
      onSubmitted: (_) => _applyAmountRange(),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 420) {
          return Column(
            children: [minimum, const SizedBox(height: 12), maximum],
          );
        }

        return Row(
          children: [
            Expanded(child: minimum),
            const SizedBox(width: 12),
            Expanded(child: maximum),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(transactionFilterProvider);

    final notifier = ref.read(transactionFilterProvider.notifier);

    final categories = ref.watch(visibleCategoriesProvider);

    final theme = Theme.of(context);

    ref.listen(currentUserProvider.select((user) => user?.id), (
      previous,
      next,
    ) {
      _sessionVersion++;

      _searchController.clear();
      _minController.clear();
      _maxController.clear();

      setState(() {
        _amountError = null;
        _advancedExpanded = false;
        _periodFieldVersion++;
      });
    });

    ref.listen(transactionFilterProvider, (previous, next) {
      _syncController(_searchController, next.search);

      if (previous?.minAmountInCents != next.minAmountInCents) {
        _syncController(_minController, _formatAmount(next.minAmountInCents));
      }

      if (previous?.maxAmountInCents != next.maxAmountInCents) {
        _syncController(_maxController, _formatAmount(next.maxAmountInCents));
      }

      if (!next.hasCustomConfiguration &&
          previous?.hasCustomConfiguration == true) {
        _minController.clear();
        _maxController.clear();

        setState(() {
          _amountError = null;
        });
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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Icon(Icons.filter_list),
                Text(
                  'Filtros de transações',
                  style: theme.textTheme.titleMedium,
                ),
                if (filter.hasActiveFilters)
                  Chip(
                    key: const ValueKey('active-filter-count'),
                    label: Text('${filter.activeFilterCount} ativos'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 8),
            Text(
              'Pesquise por descrição, observações ou categoria.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Todas'),
                  selected: filter.type == null,
                  onSelected: (_) => notifier.setType(null),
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
                  decoration: _decoration(
                    'Categoria',
                    icon: Icons.category_outlined,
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
            const SizedBox(height: 16),
            DropdownButtonFormField<TransactionPeriod>(
              key: ValueKey(
                'period-${filter.period.name}-$_periodFieldVersion',
              ),
              initialValue: filter.period,
              isExpanded: true,
              decoration: _decoration(
                'Período',
                icon: Icons.date_range_outlined,
              ),
              items: TransactionPeriod.values
                  .map(
                    (period) => DropdownMenuItem(
                      value: period,
                      child: Text(period.label),
                    ),
                  )
                  .toList(),
              onChanged: (period) {
                if (period == null) {
                  return;
                }

                if (period == TransactionPeriod.custom) {
                  _selectDateRange();
                } else {
                  notifier.setPeriod(period);
                }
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
                if (filter.hasDateFilter)
                  IconButton(
                    tooltip: 'Limpar período',
                    onPressed: notifier.clearDateRange,
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            TextButton.icon(
              key: const ValueKey('advanced-transaction-filters'),
              onPressed: () {
                setState(() {
                  _advancedExpanded = !_advancedExpanded;
                });
              },
              icon: Icon(
                _advancedExpanded ? Icons.expand_less : Icons.expand_more,
              ),
              label: Text(
                _advancedExpanded
                    ? 'Ocultar filtros avançados'
                    : 'Filtros avançados',
              ),
            ),
            if (_advancedExpanded) ...[
              const SizedBox(height: 12),
              _buildAmountFields(),
              if (_amountError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _amountError!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonal(
                    key: const ValueKey('apply-amount-filter'),
                    onPressed: _applyAmountRange,
                    child: const Text('Aplicar valores'),
                  ),
                  TextButton(
                    onPressed: _clearAmountRange,
                    child: const Text('Limpar valores'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TransactionSortOrder>(
                key: ValueKey('sort-${filter.sortOrder.name}'),
                initialValue: filter.sortOrder,
                isExpanded: true,
                decoration: _decoration('Ordenar por', icon: Icons.sort),
                items: TransactionSortOrder.values
                    .map(
                      (order) => DropdownMenuItem(
                        value: order,
                        child: Text(order.label),
                      ),
                    )
                    .toList(),
                onChanged: (order) {
                  if (order != null) {
                    notifier.setSortOrder(order);
                  }
                },
              ),
            ],
            if (filter.hasCustomConfiguration) ...[
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _clearFilters,
                icon: const Icon(Icons.filter_alt_off),
                label: const Text('Limpar filtros'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
