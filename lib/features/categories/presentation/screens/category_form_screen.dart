import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../transactions/domain/models/transaction_type.dart';
import '../../domain/models/category_input.dart';
import '../../domain/models/financial_category.dart';
import '../../domain/utils/category_validators.dart';
import '../providers/category_controller.dart';
import '../utils/category_catalog.dart';
import '../widgets/category_avatar.dart';
import '../widgets/category_icon_picker.dart';
import '../widgets/category_color_picker.dart';

class CategoryFormScreen extends ConsumerStatefulWidget {
  final FinancialCategory? category;

  const CategoryFormScreen({super.key, this.category});

  @override
  ConsumerState<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends ConsumerState<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;

  late TransactionType _type;
  late String _selectedIcon;
  late String _selectedColor;

  String? _sessionUserId;
  bool _sessionInvalidated = false;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();

    final category = widget.category;

    _sessionUserId = ref.read(currentUserProvider)?.id;

    _nameController = TextEditingController(text: category?.name ?? '');

    _type = category?.type ?? TransactionType.expense;

    _selectedIcon = category?.icon ?? CategoryCatalog.defaultIcon;

    _selectedColor = category?.color ?? CategoryCatalog.defaultColor;

    if (_sessionUserId == null ||
        (category != null && category.userId != _sessionUserId)) {
      _sessionInvalidated = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool _hasValidSession() {
    return !_sessionInvalidated &&
        _sessionUserId != null &&
        ref.read(currentUserProvider)?.id == _sessionUserId;
  }

  Future<void> _submit() async {
    if (!_hasValidSession()) {
      return;
    }

    final operation = ref.read(categoryControllerProvider);

    if (operation.isLoading) {
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    final input = CategoryInput(
      name: _nameController.text.trim(),
      type: _type,
      icon: _selectedIcon,
      color: _selectedColor,
    );

    final controller = ref.read(categoryControllerProvider.notifier);

    final success = _isEditing
        ? await controller.updateCategory(widget.category!.id, input)
        : await controller.createCategory(input);

    if (!mounted || !_hasValidSession()) {
      return;
    }

    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  Widget _buildInvalidSession() {
    return Scaffold(
      appBar: AppBar(title: const Text('Sessão alterada')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 64),
              const SizedBox(height: 20),
              Text(
                'Sua sessão foi alterada',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Por segurança, este formulário não '
                'pode mais ser utilizado. Volte e '
                'abra um novo formulário.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop(false);
                },
                child: const Text('Voltar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    final theme = Theme.of(context);

    final name = _nameController.text.trim();

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              Text('Prévia da categoria', style: theme.textTheme.bodySmall),
              const SizedBox(height: 16),
              CategoryAvatar(
                icon: _selectedIcon,
                color: _selectedColor,
                size: 80,
              ),
              const SizedBox(height: 16),
              Text(
                name.isEmpty ? 'Nome da categoria' : name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _type.label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSelector(BuildContext context, bool isLoading) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tipo de categoria',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Receita'),
              avatar: const Icon(Icons.trending_up, size: 18),
              selected: _type == TransactionType.income,
              onSelected: _isEditing || isLoading
                  ? null
                  : (_) {
                      setState(() {
                        _type = TransactionType.income;
                      });
                    },
            ),
            ChoiceChip(
              label: const Text('Despesa'),
              avatar: const Icon(Icons.trending_down, size: 18),
              selected: _type == TransactionType.expense,
              onSelected: _isEditing || isLoading
                  ? null
                  : (_) {
                      setState(() {
                        _type = TransactionType.expense;
                      });
                    },
            ),
          ],
        ),
        if (_isEditing) ...[
          const SizedBox(height: 8),
          Text(
            'O tipo da categoria não pode ser '
            'alterado após o cadastro.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildError(BuildContext context, Object? error) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: theme.colorScheme.onErrorContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              error?.toString() ?? 'Não foi possível salvar a categoria.',
              style: TextStyle(color: theme.colorScheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final currentUserId = ref.watch(
      currentUserProvider.select((user) => user?.id),
    );

    ref.listen(currentUserProvider.select((user) => user?.id), (
      previous,
      next,
    ) {
      if (next != _sessionUserId && !_sessionInvalidated) {
        FocusScope.of(context).unfocus();

        setState(() {
          _sessionInvalidated = true;
        });
      }
    });

    if (currentUserId != _sessionUserId) {
      _sessionInvalidated = true;
    }

    if (_sessionInvalidated || currentUserId == null) {
      return _buildInvalidSession();
    }

    final operation = ref.watch(categoryControllerProvider);

    final isLoading = operation.isLoading;

    return PopScope(
      canPop: !isLoading,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Editar categoria' : 'Nova categoria'),
          automaticallyImplyLeading: !isLoading,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildPreview(context),
                      const SizedBox(height: 24),

                      if (widget.category?.isDefault ?? false) ...[
                        Card(
                          margin: EdgeInsets.zero,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.lock_outline,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Text(
                                    'Esta é uma categoria '
                                    'padrão. Você pode '
                                    'personalizá-la, mas '
                                    'não pode excluí-la.',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],

                      Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildTypeSelector(context, isLoading),
                              const SizedBox(height: 24),
                              TextFormField(
                                key: const ValueKey('category-name-field'),
                                controller: _nameController,
                                enabled: !isLoading,
                                maxLength: CategoryValidators.maxNameLength,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                validator: CategoryValidators.name,
                                onChanged: (_) {
                                  setState(() {});
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Nome da categoria',
                                  hintText: 'Ex.: Academia',
                                  prefixIcon: Icon(Icons.label_outline),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: CategoryIconPicker(
                            selectedIcon: _selectedIcon,
                            selectedColor: _selectedColor,
                            enabled: !isLoading,
                            onChanged: (value) {
                              setState(() {
                                _selectedIcon = value;
                              });
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: CategoryColorPicker(
                            selectedColor: _selectedColor,
                            enabled: !isLoading,
                            onChanged: (value) {
                              setState(() {
                                _selectedColor = value;
                              });
                            },
                          ),
                        ),
                      ),

                      if (operation.hasError) ...[
                        const SizedBox(height: 16),
                        _buildError(context, operation.error),
                      ],

                      const SizedBox(height: 24),

                      FilledButton.icon(
                        key: const ValueKey('save-category-button'),
                        onPressed: isLoading ? null : _submit,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        icon: isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          isLoading
                              ? 'Salvando...'
                              : _isEditing
                              ? 'Salvar alterações'
                              : 'Salvar categoria',
                        ),
                      ),

                      const SizedBox(height: 12),

                      OutlinedButton(
                        onPressed: isLoading
                            ? null
                            : () {
                                Navigator.of(context).pop(false);
                              },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: const Text('Cancelar'),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
