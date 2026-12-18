enum TransactionType {
  income,
  expense;

  String get label {
    switch (this) {
      case TransactionType.income:
        return 'Receita';
      case TransactionType.expense:
        return 'Despesa';
    }
  }

  String get databaseValue => name;

  bool get isIncome => this == TransactionType.income;

  bool get isExpense => this == TransactionType.expense;

  static TransactionType fromString(String value) {
    switch (value) {
      case 'income':
        return TransactionType.income;
      case 'expense':
        return TransactionType.expense;
      default:
        throw FormatException('Tipo de transação inválido: $value');
    }
  }
}
