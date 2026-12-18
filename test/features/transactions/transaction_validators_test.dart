import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/transactions/domain/models/transaction_input.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';
import 'package:finantrack/features/transactions/domain/utils/transaction_validators.dart';

void main() {
  group('TransactionValidators - descrição', () {
    test('Aceita descrição válida', () {
      expect(TransactionValidators.description('Supermercado'), isNull);
    });

    test('Rejeita descrição nula', () {
      expect(TransactionValidators.description(null), isNotNull);
    });

    test('Rejeita descrição vazia', () {
      expect(TransactionValidators.description(''), isNotNull);
    });

    test('Rejeita descrição somente com espaços', () {
      expect(TransactionValidators.description('   '), isNotNull);
    });

    test('Aceita descrição com 150 caracteres', () {
      expect(TransactionValidators.description('a' * 150), isNull);
    });

    test('Rejeita descrição acima do limite', () {
      expect(TransactionValidators.description('a' * 151), isNotNull);
    });
  });

  group('TransactionValidators - categoria', () {
    test('Aceita categoria válida', () {
      expect(TransactionValidators.category('category-001'), isNull);
    });

    test('Rejeita categoria nula', () {
      expect(TransactionValidators.category(null), isNotNull);
    });

    test('Rejeita categoria vazia', () {
      expect(TransactionValidators.category(''), isNotNull);
    });
  });

  group('TransactionValidators - valor', () {
    test('Aceita valor inteiro', () {
      expect(TransactionValidators.parseAmountToCents('100'), 10000);
    });

    test('Aceita valor com duas casas decimais', () {
      expect(TransactionValidators.parseAmountToCents('100,50'), 10050);
    });

    test('Aceita valor com uma casa decimal', () {
      expect(TransactionValidators.parseAmountToCents('10,5'), 1050);
    });

    test('Aceita separador brasileiro de milhares', () {
      expect(TransactionValidators.parseAmountToCents('1.250,75'), 125075);
    });

    test('Aceita símbolo monetário', () {
      expect(TransactionValidators.parseAmountToCents(r'R$ 7.500,00'), 750000);
    });

    test('Aceita valor de um centavo', () {
      expect(TransactionValidators.parseAmountToCents('0,01'), 1);
    });

    test('Rejeita valor negativo', () {
      expect(TransactionValidators.parseAmountToCents('-100'), isNull);
    });

    test('Rejeita letras', () {
      expect(TransactionValidators.parseAmountToCents('abc'), isNull);
    });

    test('Rejeita mais de duas casas decimais', () {
      expect(TransactionValidators.parseAmountToCents('10,123'), isNull);
    });

    test('Rejeita separador de milhares inválido', () {
      expect(TransactionValidators.parseAmountToCents('12.50,00'), isNull);
    });

    test('Rejeita valor vazio', () {
      expect(TransactionValidators.amount(''), isNotNull);
    });

    test('Rejeita valor nulo', () {
      expect(TransactionValidators.amount(null), isNotNull);
    });

    test('Rejeita valor zero', () {
      expect(TransactionValidators.amount('0,00'), isNotNull);
    });

    test('Aceita valor positivo', () {
      expect(TransactionValidators.amount('150,75'), isNull);
    });

    test('Rejeita centavos negativos', () {
      expect(TransactionValidators.amountInCents(-100), isNotNull);
    });

    test('Aceita o limite máximo do PostgreSQL', () {
      expect(
        TransactionValidators.parseAmountToCents('999.999.999.999,99'),
        TransactionValidators.maxAmountInCents,
      );
    });

    test('Rejeita valor acima do limite', () {
      expect(
        TransactionValidators.parseAmountToCents('1.000.000.000.000,00'),
        isNull,
      );
    });

    test('Rejeita centavos acima do limite', () {
      expect(
        TransactionValidators.amountInCents(
          TransactionValidators.maxAmountInCents + 1,
        ),
        isNotNull,
      );
    });

    test('Formata centavos para o formulário', () {
      expect(TransactionValidators.formatAmountForInput(15075), '150,75');
    });

    test('Formata valor de um centavo', () {
      expect(TransactionValidators.formatAmountForInput(1), '0,01');
    });

    test('Preserva precisão monetária', () {
      final first = TransactionValidators.parseAmountToCents('0,10')!;

      final second = TransactionValidators.parseAmountToCents('0,20')!;

      expect(first + second, 30);
    });
  });

  group('TransactionValidators - data', () {
    test('Aceita data válida', () {
      expect(TransactionValidators.date(DateTime(2026, 12, 17)), isNull);
    });

    test('Rejeita data nula', () {
      expect(TransactionValidators.date(null), isNotNull);
    });

    test('Rejeita data anterior a 1900', () {
      expect(TransactionValidators.date(DateTime(1899)), isNotNull);
    });

    test('Rejeita data posterior a 2100', () {
      expect(TransactionValidators.date(DateTime(2101)), isNotNull);
    });
  });

  group('TransactionValidators - observações', () {
    test('Aceita observações nulas', () {
      expect(TransactionValidators.notes(null), isNull);
    });

    test('Aceita observações vazias', () {
      expect(TransactionValidators.notes(''), isNull);
    });

    test('Aceita observações dentro do limite', () {
      expect(TransactionValidators.notes('a' * 1000), isNull);
    });

    test('Rejeita observações acima do limite', () {
      expect(TransactionValidators.notes('a' * 1001), isNotNull);
    });
  });

  group('TransactionValidators - entrada completa', () {
    TransactionInput createInput({
      String description = 'Supermercado',
      String categoryId = 'category-001',
      int amountInCents = 15075,
      String? notes,
    }) {
      return TransactionInput(
        categoryId: categoryId,
        description: description,
        amountInCents: amountInCents,
        type: TransactionType.expense,
        transactionDate: DateTime(2026, 12, 17),
        notes: notes,
      );
    }

    test('Aceita transação completa válida', () {
      expect(TransactionValidators.validateInput(createInput()), isNull);
    });

    test('Rejeita transação sem descrição', () {
      expect(
        TransactionValidators.validateInput(createInput(description: '')),
        isNotNull,
      );
    });

    test('Rejeita transação sem categoria', () {
      expect(
        TransactionValidators.validateInput(createInput(categoryId: '')),
        isNotNull,
      );
    });

    test('Rejeita transação com valor zero', () {
      expect(
        TransactionValidators.validateInput(createInput(amountInCents: 0)),
        isNotNull,
      );
    });

    test('Rejeita transação com observações extensas', () {
      expect(
        TransactionValidators.validateInput(createInput(notes: 'a' * 1001)),
        isNotNull,
      );
    });
  });
}
