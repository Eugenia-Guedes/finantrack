import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/features/categories/domain/models/category_input.dart';
import 'package:finantrack/features/categories/domain/utils/category_validators.dart';
import 'package:finantrack/features/transactions/domain/models/transaction_type.dart';

void main() {
  group('CategoryValidators - Nome', () {
    test('01 - deve aceitar um nome válido', () {
      expect(CategoryValidators.name('Academia'), isNull);
    });

    test('02 - deve rejeitar nome nulo', () {
      expect(CategoryValidators.name(null), isNotNull);
    });

    test('03 - deve rejeitar nome vazio', () {
      expect(CategoryValidators.name(''), isNotNull);
    });

    test('04 - deve rejeitar nome contendo apenas espaços', () {
      expect(CategoryValidators.name('   '), isNotNull);
    });

    test('05 - deve aceitar nome com espaços externos', () {
      expect(CategoryValidators.name('  Academia  '), isNull);
    });

    test('06 - deve aceitar nome com exatamente 50 caracteres', () {
      final name = List.filled(50, 'A').join();

      expect(CategoryValidators.name(name), isNull);
    });

    test('07 - deve rejeitar nome com 51 caracteres', () {
      final name = List.filled(51, 'A').join();

      expect(CategoryValidators.name(name), isNotNull);
    });

    test('08 - deve aceitar caracteres acentuados', () {
      expect(CategoryValidators.name('Alimentação'), isNull);
      expect(CategoryValidators.name('Educação'), isNull);
      expect(CategoryValidators.name('Saúde'), isNull);
    });

    test('09 - deve aceitar nomes compostos', () {
      expect(CategoryValidators.name('Contas e serviços'), isNull);
    });

    test('10 - deve considerar o tamanho após remover espaços', () {
      final name = '  ${List.filled(50, 'A').join()}  ';

      expect(CategoryValidators.name(name), isNull);
    });
  });

  group('CategoryValidators - Ícone', () {
    test('11 - deve aceitar identificador válido', () {
      expect(CategoryValidators.icon('fitness_center'), isNull);
    });

    test('12 - deve rejeitar ícone nulo', () {
      expect(CategoryValidators.icon(null), isNotNull);
    });

    test('13 - deve rejeitar ícone vazio', () {
      expect(CategoryValidators.icon(''), isNotNull);
    });

    test('14 - deve rejeitar ícone contendo apenas espaços', () {
      expect(CategoryValidators.icon('   '), isNotNull);
    });

    test('15 - deve aceitar letras minúsculas', () {
      expect(CategoryValidators.icon('home'), isNull);
    });

    test('16 - deve aceitar underscores', () {
      expect(CategoryValidators.icon('shopping_cart'), isNull);
    });

    test('17 - deve aceitar números após a primeira letra', () {
      expect(CategoryValidators.icon('icon2'), isNull);
    });

    test('18 - deve rejeitar identificador iniciado por número', () {
      expect(CategoryValidators.icon('2icon'), isNotNull);
    });

    test('19 - deve rejeitar identificador iniciado por underscore', () {
      expect(CategoryValidators.icon('_home'), isNotNull);
    });

    test('20 - deve rejeitar letras maiúsculas', () {
      expect(CategoryValidators.icon('Home'), isNotNull);
    });

    test('21 - deve rejeitar espaços internos', () {
      expect(CategoryValidators.icon('fitness center'), isNotNull);
    });

    test('22 - deve rejeitar hífens', () {
      expect(CategoryValidators.icon('shopping-cart'), isNotNull);
    });

    test('23 - deve rejeitar caracteres especiais', () {
      expect(CategoryValidators.icon('home!'), isNotNull);
      expect(CategoryValidators.icon('home@'), isNotNull);
    });

    test('24 - deve aceitar identificador com 50 caracteres', () {
      final icon = List.filled(50, 'a').join();

      expect(CategoryValidators.icon(icon), isNull);
    });

    test('25 - deve rejeitar identificador com 51 caracteres', () {
      final icon = List.filled(51, 'a').join();

      expect(CategoryValidators.icon(icon), isNotNull);
    });

    test('26 - deve aceitar espaços externos', () {
      expect(CategoryValidators.icon('  restaurant  '), isNull);
    });
  });

  group('CategoryValidators - Cor', () {
    test('27 - deve aceitar hexadecimal válido', () {
      expect(CategoryValidators.color('#059669'), isNull);
    });

    test('28 - deve aceitar hexadecimal minúsculo', () {
      expect(CategoryValidators.color('#8b5cf6'), isNull);
    });

    test('29 - deve aceitar hexadecimal maiúsculo', () {
      expect(CategoryValidators.color('#ABCDEF'), isNull);
    });

    test('30 - deve aceitar hexadecimal com letras mistas', () {
      expect(CategoryValidators.color('#AbCdEf'), isNull);
    });

    test('31 - deve aceitar a cor preta', () {
      expect(CategoryValidators.color('#000000'), isNull);
    });

    test('32 - deve aceitar a cor branca', () {
      expect(CategoryValidators.color('#FFFFFF'), isNull);
    });

    test('33 - deve rejeitar cor nula', () {
      expect(CategoryValidators.color(null), isNotNull);
    });

    test('34 - deve rejeitar cor vazia', () {
      expect(CategoryValidators.color(''), isNotNull);
    });

    test('35 - deve rejeitar cor contendo apenas espaços', () {
      expect(CategoryValidators.color('   '), isNotNull);
    });

    test('36 - deve rejeitar hexadecimal sem cerquilha', () {
      expect(CategoryValidators.color('059669'), isNotNull);
    });

    test('37 - deve rejeitar hexadecimal abreviado', () {
      expect(CategoryValidators.color('#FFF'), isNotNull);
    });

    test('38 - deve rejeitar hexadecimal com oito dígitos', () {
      expect(CategoryValidators.color('#FF059669'), isNotNull);
    });

    test('39 - deve rejeitar caracteres não hexadecimais', () {
      expect(CategoryValidators.color('#ZZZZZZ'), isNotNull);
    });

    test('40 - deve rejeitar nomes de cores', () {
      expect(CategoryValidators.color('red'), isNotNull);
      expect(CategoryValidators.color('green'), isNotNull);
    });

    test('41 - deve aceitar espaços externos', () {
      expect(CategoryValidators.color('  #059669  '), isNull);
    });
  });

  group('CategoryValidators - Entrada completa', () {
    test('42 - deve aceitar uma categoria válida', () {
      const input = CategoryInput(
        name: 'Academia',
        type: TransactionType.expense,
        icon: 'fitness_center',
        color: '#8B5CF6',
      );

      expect(CategoryValidators.validateInput(input), isNull);
    });

    test('43 - deve rejeitar categoria com nome inválido', () {
      const input = CategoryInput(
        name: '',
        type: TransactionType.expense,
        icon: 'fitness_center',
        color: '#8B5CF6',
      );

      expect(
        CategoryValidators.validateInput(input),
        'Informe o nome da categoria.',
      );
    });

    test('44 - deve rejeitar categoria com ícone inválido', () {
      const input = CategoryInput(
        name: 'Academia',
        type: TransactionType.expense,
        icon: '',
        color: '#8B5CF6',
      );

      expect(CategoryValidators.validateInput(input), 'Selecione um ícone.');
    });

    test('45 - deve rejeitar categoria com cor inválida', () {
      const input = CategoryInput(
        name: 'Academia',
        type: TransactionType.expense,
        icon: 'fitness_center',
        color: 'purple',
      );

      expect(
        CategoryValidators.validateInput(input),
        'A cor selecionada é inválida.',
      );
    });

    test('46 - deve retornar primeiro erro de validação', () {
      const input = CategoryInput(
        name: '',
        type: TransactionType.expense,
        icon: '',
        color: '',
      );

      expect(
        CategoryValidators.validateInput(input),
        'Informe o nome da categoria.',
      );
    });

    test('47 - deve aceitar categoria de receita válida', () {
      const input = CategoryInput(
        name: 'Comissões',
        type: TransactionType.income,
        icon: 'payments',
        color: '#10B981',
      );

      expect(CategoryValidators.validateInput(input), isNull);
    });

    test('48 - deve aceitar entrada que será normalizada', () {
      const input = CategoryInput(
        name: '  Academia  ',
        type: TransactionType.expense,
        icon: '  fitness_center  ',
        color: '  #8b5cf6  ',
      );

      expect(CategoryValidators.validateInput(input), isNull);
    });
  });
}
