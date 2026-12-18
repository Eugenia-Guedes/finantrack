import '../models/transaction_input.dart';

class TransactionValidators {
  TransactionValidators._();

  static const int maxDescriptionLength = 150;
  static const int maxNotesLength = 1000;

  // Limite correspondente ao NUMERIC(14,2).
  static const int maxAmountInCents = 99999999999999;

  static String? description(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Informe a descrição.';
    }

    if (text.length > maxDescriptionLength) {
      return 'A descrição deve ter até '
          '$maxDescriptionLength caracteres.';
    }

    return null;
  }

  static String? category(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Selecione uma categoria.';
    }

    return null;
  }

  static String? amount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Informe o valor.';
    }

    final cents = parseAmountToCents(value);

    if (cents == null) {
      return 'Informe um valor monetário válido.';
    }

    return amountInCents(cents);
  }

  static String? amountInCents(int value) {
    if (value <= 0) {
      return 'O valor deve ser maior que zero.';
    }

    if (value > maxAmountInCents) {
      return 'O valor informado excede o limite permitido.';
    }

    return null;
  }

  static String? date(DateTime? value) {
    if (value == null) {
      return 'Selecione uma data.';
    }

    if (value.year < 1900 || value.year > 2100) {
      return 'Informe uma data válida.';
    }

    return null;
  }

  static String? notes(String? value) {
    final text = value?.trim() ?? '';

    if (text.length > maxNotesLength) {
      return 'As observações devem ter até '
          '$maxNotesLength caracteres.';
    }

    return null;
  }

  static int? parseAmountToCents(String value) {
    var text = value.trim();

    if (text.startsWith(r'R$')) {
      text = text.substring(2).trim();
    }

    if (text.isEmpty) {
      return null;
    }

    final pattern = RegExp(r'^(?:\d+|\d{1,3}(?:\.\d{3})+)(?:,\d{1,2})?$');

    if (!pattern.hasMatch(text)) {
      return null;
    }

    final normalized = text.replaceAll('.', '');
    final parts = normalized.split(',');

    final integerPart = int.tryParse(parts[0]);

    if (integerPart == null) {
      return null;
    }

    if (integerPart > maxAmountInCents ~/ 100) {
      return null;
    }

    final decimalPart = parts.length == 2
        ? int.tryParse(parts[1].padRight(2, '0'))
        : 0;

    if (decimalPart == null) {
      return null;
    }

    final cents = integerPart * 100 + decimalPart;

    if (cents > maxAmountInCents) {
      return null;
    }

    return cents;
  }

  static String formatAmountForInput(int cents) {
    if (cents < 0) {
      throw ArgumentError('O valor não pode ser negativo.');
    }

    final integerPart = cents ~/ 100;

    final decimalPart = (cents % 100).toString().padLeft(2, '0');

    return '$integerPart,$decimalPart';
  }

  static String? validateInput(TransactionInput input) {
    return description(input.description) ??
        category(input.categoryId) ??
        amountInCents(input.amountInCents) ??
        date(input.transactionDate) ??
        notes(input.notes);
  }
}
