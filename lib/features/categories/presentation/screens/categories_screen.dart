import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/models/financial_category.dart';
import '../providers/category_controller.dart';
import '../providers/category_filter_provider.dart';
import '../providers/category_provider.dart';
import '../providers/category_summary_provider.dart';
import '../widgets/category_empty_state.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/category_list_item.dart';
import '../widgets/category_summary_cards.dart';
import '../widgets/delete_category_dialog.dart';
import 'category_form_screen.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  int _sessionVersion = 0;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(categoriesProvider);

    try {
      await ref.read(categoriesProvider.future);
    } catch (_) {
      // O estado de erro será exibido pelos providers.
    }
  }

  void _showMessage(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final theme = Theme.of(context);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? theme.colorScheme.error : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    FinancialCategory? category,
  }) async {
    final userId = ref.read(currentUserProvider)?.id;
    final sessionVersion = _sessionVersion;

    if (userId == null) {
      return;
    }

    if (category != null && category.userId != userId) {
      return;
    }

    if (ref.read(categoryControllerProvider).isLoading) {
      return;
    }

    ref.read(categoryControllerProvider.notifier).clearError();

    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => CategoryFormScreen(category: category),
      ),
    );

    if (!context.mounted) {
      return;
    }

    if (_sessionVersion != sessionVersion ||
        ref.read(currentUserProvider)?.id != userId) {
      return;
    }

    if (result == true) {
      _showMessage(
        context,
        category == null
            ? 'Categoria cadastrada com sucesso!'
            : 'Categoria atualizada com sucesso!',
      );
    }
  }

  Future<void> _deleteCategory(
    BuildContext context,
    WidgetRef ref,
    FinancialCategory category,
  ) async {
    final userId = ref.read(currentUserProvider)?.id;
    final sessionVersion = _sessionVersion;

    if (userId == null || category.userId != userId || category.isDefault) {
      return;
    }

    if (ref.read(categoryControllerProvider).isLoading) {
      return;
    }

    final confirmed = await DeleteCategoryDialog.show(context, category);

    if (!context.mounted || !confirmed) {
      return;
    }

    if (_sessionVersion != sessionVersion ||
        ref.read(currentUserProvider)?.id != userId) {
      return;
    }

    if (ref.read(categoryControllerProvider).isLoading) {
      return;
    }

    final controller = ref.read(categoryControllerProvider.notifier);

    controller.clearError();

    final success = await controller.deleteCategory(category.id);

    if (!context.mounted) {
      return;
    }

    if (_sessionVersion != sessionVersion ||
        ref.read(currentUserProvider)?.id != userId) {
      return;
    }

    if (success) {
      _showMessage(context, 'Categoria excluída com sucesso!');

      return;
    }

    final operation = ref.read(categoryControllerProvider);

    if (operation.hasError) {
      _showMessage(context, operation.error.toString(), isError: true);
    }
  }

  Widget _buildHeader(
    BuildContext context, {
    required VoidCallback? onCreate,
    required VoidCallback onRefresh,
  }) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;

        final heading = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Minhas categorias',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Personalize a organização das suas '
              'receitas e despesas.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );

        final actions = Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton(
              tooltip: 'Atualizar categorias',
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
            ),
            FilledButton.icon(
              key: const ValueKey('new-category-button'),
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('Nova categoria'),
            ),
          ],
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [heading, const SizedBox(height: 16), actions],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: heading),
            const SizedBox(width: 16),
            actions,
          ],
        );
      },
    );
  }

  Widget _buildLoading() {
    return const Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Carregando categorias...'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, VoidCallback onRetry) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'Não foi possível carregar as categorias',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Verifique sua conexão e tente novamente.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryList(
    BuildContext context,
    WidgetRef ref,
    List<FinancialCategory> categories, {
    required bool isLoading,
  }) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Categorias cadastradas',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${categories.length} '
                    '${categories.length == 1 ? 'categoria' : 'categorias'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            for (var index = 0; index < categories.length; index++) ...[
              CategoryListItem(
                key: ValueKey(categories[index].id),
                category: categories[index],
                enabled: !isLoading,
                onEdit: () =>
                    _openForm(context, ref, category: categories[index]),
                onDelete: () =>
                    _deleteCategory(context, ref, categories[index]),
              ),
              if (index < categories.length - 1) const Divider(height: 1),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(currentUserProvider.select((user) => user?.id), (
      previous,
      next,
    ) {
      if (previous != next) {
        _sessionVersion++;
      }
    });

    final user = ref.watch(currentUserProvider);

    final categories = ref.watch(filteredCategoriesProvider);

    final summary = ref.watch(categorySummaryProvider);

    final filter = ref.watch(categoryFilterProvider);

    final operation = ref.watch(categoryControllerProvider);

    final isLoading = operation.isLoading;

    if (user == null) {
      return const Center(child: Text('Entre na sua conta para continuar.'));
    }

    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 600;

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(compact ? 12 : 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(
                      context,
                      onCreate: isLoading
                          ? null
                          : () => _openForm(context, ref),
                      onRefresh: () => _refresh(ref),
                    ),

                    const SizedBox(height: 24),

                    if (!summary.isLoading &&
                        !summary.hasError &&
                        summary.hasValue) ...[
                      CategorySummaryCards(summary: summary.requireValue),
                      const SizedBox(height: 24),
                    ],

                    const CategoryFilterBar(),

                    const SizedBox(height: 24),

                    if (isLoading) ...[
                      const LinearProgressIndicator(),
                      const SizedBox(height: 12),
                    ],

                    if (categories.isLoading)
                      _buildLoading()
                    else if (categories.hasError)
                      _buildError(context, () => _refresh(ref))
                    else
                      categories.when(
                        loading: _buildLoading,
                        error: (_, _) =>
                            _buildError(context, () => _refresh(ref)),
                        data: (items) {
                          if (items.isEmpty) {
                            return CategoryEmptyState(
                              hasActiveFilters: filter.hasActiveFilters,
                              onClearFilters: () {
                                ref
                                    .read(categoryFilterProvider.notifier)
                                    .clearFilters();
                              },
                              onCreate: () {
                                if (!isLoading) {
                                  _openForm(context, ref);
                                }
                              },
                            );
                          }

                          return _buildCategoryList(
                            context,
                            ref,
                            items,
                            isLoading: isLoading,
                          );
                        },
                      ),

                    const SizedBox(height: 24),

                    Text(
                      'As categorias ajudam a organizar '
                      'suas movimentações e acompanhar '
                      'seus hábitos financeiros.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
