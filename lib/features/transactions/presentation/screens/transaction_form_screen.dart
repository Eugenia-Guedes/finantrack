import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:finantrack/core/theme/app_colors.dart';
import 'package:finantrack/features/categories/presentation/providers/category_provider.dart';
import 'package:finantrack/features/categories/presentation/utils/category_catalog.dart';
import 'package:finantrack/features/transactions/domain/models/financial_transaction.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_input.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';
import 'package:finantrack/features/transactions/domain/utils/transaction_validators.dart';
import 'package:finantrack/features/transactions/presentation/providers/transaction_provider.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  final FinancialTransaction? transaction;

  const TransactionFormScreen({super.key, this.transaction});

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _descriptionController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;

  late TransactionType _type;
  late DateTime _transactionDate;

  String? _categoryId;
  late final String? _sessionUserId;

  bool _sessionInvalidated = false;

  bool get _hasValidSession {
    final currentUserId = ref.read(currentUserProvider)?.id;

    return !_sessionInvalidated &&
        _sessionUserId != null &&
        currentUserId == _sessionUserId &&
        (widget.transaction == null ||
            widget.transaction!.userId == _sessionUserId);
  }

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    _sessionUserId = ref.read(currentUserProvider)?.id;

    final transaction = widget.transaction;

    _type = transaction?.type ?? TransactionType.expense;

    _categoryId = transaction?.categoryId;

    _transactionDate = transaction?.transactionDate ?? DateTime.now();

    _descriptionController = TextEditingController(
      text: transaction?.description ?? '',
    );

    _amountController = TextEditingController(
      text: transaction == null
          ? ''
          : TransactionValidators.formatAmountForInput(
              transaction.amountInCents,
            ),
    );

    _notesController = TextEditingController(text: transaction?.notes ?? '');
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  void _changeType(TransactionType type) {
    if (_type == type) {
      return;
    }

    setState(() {
      _type = type;
      _categoryId = null;
    });
  }

  Future<void> _selectDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: _transactionDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Data da transação',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
    );

    if (!mounted || result == null) {
      return;
    }

    setState(() {
      _transactionDate = result;
    });
  }

  Future<void> _submit() async {
    if (!_hasValidSession) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sua sessão foi alterada. Abra o formulário novamente.',
          ),
        ),
      );

      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final categories = ref.read(categoriesByTypeProvider(_type));

    final categoryIsValid =
        categories.asData?.value.any(
          (category) =>
              category.id == _categoryId && category.userId == _sessionUserId,
        ) ??
        false;

    if (!categoryIsValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione uma categoria válida.')),
      );

      return;
    }

    final amountInCents = TransactionValidators.parseAmountToCents(
      _amountController.text,
    );

    if (amountInCents == null) {
      return;
    }

    FocusScope.of(context).unfocus();

    final input = TransactionInput(
      categoryId: _categoryId!,
      description: _descriptionController.text,
      amountInCents: amountInCents,
      type: _type,
      transactionDate: _transactionDate,
      notes: _notesController.text,
    );

    final controller = ref.read(transactionControllerProvider.notifier);

    final success = _isEditing
        ? await controller.updateTransaction(widget.transaction!.id, input)
        : await controller.createTransaction(input);

    if (!mounted || !_hasValidSession) {
      return;
    }

    if (success) {
      Navigator.of(context).pop(true);
    }
  }

  InputDecoration _decoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
      if (next != _sessionUserId && mounted) {
        setState(() {
          _sessionInvalidated = true;
        });

        FocusScope.of(context).unfocus();
      }
    });

    final sessionIsValid =
        !_sessionInvalidated &&
        _sessionUserId != null &&
        currentUserId == _sessionUserId &&
        (widget.transaction == null ||
            widget.transaction!.userId == _sessionUserId);

    if (!sessionIsValid) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sessão alterada')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 64,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 24),
                Text(
                  'Sua sessão foi alterada',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Por segurança, este formulário não está '
                  'mais disponível. Abra um novo formulário '
                  'para continuar.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).maybePop();
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Voltar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final operation = ref.watch(transactionControllerProvider);

    final categories = ref.watch(categoriesByTypeProvider(_type));

    final isLoading = operation.isLoading;

    final color = _type == TransactionType.income
        ? AppColors.income
        : AppColors.expense;

    final dateLabel = DateFormat('dd/MM/yyyy').format(_transactionDate);

    return PopScope(
      canPop: !isLoading,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Editar transação' : 'Nova transação'),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Tipo de transação',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _TypeButton(
                              label: 'Receita',
                              icon: Icons.arrow_downward,
                              color: AppColors.income,
                              selected: _type == TransactionType.income,
                              onTap: isLoading
                                  ? null
                                  : () => _changeType(TransactionType.income),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _TypeButton(
                              label: 'Despesa',
                              icon: Icons.arrow_upward,
                              color: AppColors.expense,
                              selected: _type == TransactionType.expense,
                              onTap: isLoading
                                  ? null
                                  : () => _changeType(TransactionType.expense),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _amountController,
                        enabled: !isLoading,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: TransactionValidators.amount,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Valor',
                          hintText: '0,00',
                          prefixText: 'R\$ ',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _descriptionController,
                        enabled: !isLoading,
                        maxLength: TransactionValidators.maxDescriptionLength,
                        textCapitalization: TextCapitalization.sentences,
                        validator: TransactionValidators.description,
                        decoration: _decoration(
                          label: 'Descrição',
                          icon: Icons.description_outlined,
                          hint: 'Ex.: Supermercado',
                        ),
                      ),
                      const SizedBox(height: 16),
                      categories.when(
                        skipLoadingOnRefresh: false,
                        skipLoadingOnReload: false,
                        loading: () => const LinearProgressIndicator(),
                        error: (error, stackTrace) => Column(
                          children: [
                            const Text(
                              'Não foi possível carregar '
                              'as categorias.',
                            ),
                            TextButton.icon(
                              onPressed: isLoading
                                  ? null
                                  : () => ref.invalidate(categoriesProvider),
                              icon: const Icon(Icons.refresh),
                              label: const Text('Tentar novamente'),
                            ),
                          ],
                        ),
                        data: (items) {
                          final selected =
                              items.any((item) => item.id == _categoryId)
                              ? _categoryId
                              : null;

                          return DropdownButtonFormField<String>(
                            key: ValueKey('${_type.name}-$selected'),
                            initialValue: selected,
                            isExpanded: true,
                            validator: TransactionValidators.category,
                            decoration: _decoration(
                              label: 'Categoria',
                              icon: Icons.category_outlined,
                            ),
                            items: items.map((category) {
                              return DropdownMenuItem<String>(
                                value: category.id,
                                child: Row(
                                  children: [
                                    Icon(
                                      CategoryCatalog.iconFor(category.icon),
                                      color: CategoryCatalog.colorFor(
                                        category.color,
                                      ),
                                      size: 22,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        category.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: isLoading
                                ? null
                                : (value) {
                                    setState(() {
                                      _categoryId = value;
                                    });
                                  },
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      OutlinedButton.icon(
                        onPressed: isLoading ? null : _selectDate,
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text('Data: $dateLabel'),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _notesController,
                        enabled: !isLoading,
                        maxLines: 3,
                        maxLength: TransactionValidators.maxNotesLength,
                        validator: TransactionValidators.notes,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: _decoration(
                          label: 'Observações (opcional)',
                          icon: Icons.notes_outlined,
                        ),
                      ),
                      if (operation.hasError && !isLoading) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            operation.error.toString(),
                            style: TextStyle(
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed:
                            isLoading ||
                                categories.isLoading ||
                                categories.hasError ||
                                (categories.asData?.value.isEmpty ?? true)
                            ? null
                            : _submit,
                        icon: isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check),
                        label: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            isLoading
                                ? 'Salvando...'
                                : _isEditing
                                ? 'Salvar alterações'
                                : 'Salvar transação',
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: isLoading
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Text('Cancelar'),
                        ),
                      ),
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

class _TypeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  const _TypeButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: selected ? color.withValues(alpha: 0.12) : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? color : theme.colorScheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 8),
              Text(
                label,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
