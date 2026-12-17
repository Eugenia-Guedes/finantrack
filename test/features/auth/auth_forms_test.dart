import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finantrack/app.dart';
import 'package:finantrack/core/router/app_router.dart';
import 'package:finantrack/features/auth/presentation/providers/auth_provider.dart';

import 'fakes/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeAuthRepository();

    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
  });

  tearDown(() async {
    container.dispose();
    await repository.dispose();
  });

  Future<void> openScreen(WidgetTester tester, String route) async {
    await tester.binding.setSurfaceSize(const Size(1280, 1000));

    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const FinanTrackApp(),
      ),
    );

    await tester.pumpAndSettle();

    container.read(appRouterProvider).go(route);

    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).last;

    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fillLogin(
    WidgetTester tester, {
    String email = 'teste@example.com',
    String password = 'Senha@123',
  }) async {
    final fields = find.byType(TextFormField);

    await tester.enterText(fields.at(0), email);
    await tester.enterText(fields.at(1), password);
  }

  Future<void> fillRegister(
    WidgetTester tester, {
    String name = 'Usuário Teste',
    String email = 'novo@example.com',
    String password = 'Senha@123',
    String confirmation = 'Senha@123',
  }) async {
    final fields = find.byType(TextFormField);

    await tester.enterText(fields.at(0), name);
    await tester.enterText(fields.at(1), email);
    await tester.enterText(fields.at(2), password);
    await tester.enterText(fields.at(3), confirmation);
  }

  group('Formulário de login', () {
    testWidgets('Exibe os campos de e-mail e senha', (tester) async {
      await openScreen(tester, '/login');

      expect(find.byType(TextFormField), findsNWidgets(2));

      expect(find.text('E-mail'), findsOneWidget);
      expect(find.text('Senha'), findsOneWidget);
    });

    testWidgets('Valida campos obrigatórios', (tester) async {
      await openScreen(tester, '/login');

      await tapText(tester, 'Entrar');

      expect(find.text('Informe seu e-mail.'), findsOneWidget);

      expect(find.text('Informe sua senha.'), findsOneWidget);
    });

    testWidgets('Rejeita e-mail inválido', (tester) async {
      await openScreen(tester, '/login');

      await fillLogin(tester, email: 'email-invalido');

      await tapText(tester, 'Entrar');

      expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    });

    testWidgets('Permite mostrar e ocultar a senha', (tester) async {
      await openScreen(tester, '/login');

      final passwordField = find.byType(EditableText).at(1);

      expect(tester.widget<EditableText>(passwordField).obscureText, isTrue);

      await tester.tap(find.byTooltip('Mostrar senha'));

      await tester.pumpAndSettle();

      expect(tester.widget<EditableText>(passwordField).obscureText, isFalse);

      await tester.tap(find.byTooltip('Ocultar senha'));

      await tester.pumpAndSettle();

      expect(tester.widget<EditableText>(passwordField).obscureText, isTrue);
    });

    testWidgets('Login válido redireciona para dashboard', (tester) async {
      await openScreen(tester, '/login');

      await fillLogin(tester);

      await tapText(tester, 'Entrar');

      expect(find.text('Visão geral'), findsOneWidget);

      expect(repository.isAuthenticated, isTrue);
    });

    testWidgets('Exibe mensagem quando login falha', (tester) async {
      await openScreen(tester, '/login');

      repository.shouldFail = true;

      await fillLogin(tester);

      await tapText(tester, 'Entrar');

      expect(
        find.text(
          'Não foi possível concluir a operação. '
          'Tente novamente.',
        ),
        findsOneWidget,
      );

      expect(repository.isAuthenticated, isFalse);
    });

    testWidgets('Permite navegar para cadastro', (tester) async {
      await openScreen(tester, '/login');

      await tapText(tester, 'Cadastre-se');

      expect(find.text('Crie sua conta'), findsOneWidget);
    });

    testWidgets('Permite navegar para recuperação de senha', (tester) async {
      await openScreen(tester, '/login');

      await tapText(tester, 'Esqueci minha senha');

      expect(find.text('Esqueceu sua senha?'), findsOneWidget);
    });
  });

  group('Formulário de cadastro', () {
    testWidgets('Exibe quatro campos de cadastro', (tester) async {
      await openScreen(tester, '/register');

      expect(find.byType(TextFormField), findsNWidgets(4));
    });

    testWidgets('Valida campos obrigatórios', (tester) async {
      await openScreen(tester, '/register');

      await tapText(tester, 'Criar conta');

      expect(find.text('Informe seu nome completo.'), findsOneWidget);

      expect(find.text('Informe seu e-mail.'), findsOneWidget);

      expect(find.text('Informe uma senha.'), findsOneWidget);

      expect(find.text('Confirme sua senha.'), findsOneWidget);
    });

    testWidgets('Rejeita senha curta', (tester) async {
      await openScreen(tester, '/register');

      await fillRegister(tester, password: 'Ab@12', confirmation: 'Ab@12');

      await tapText(tester, 'Criar conta');

      expect(
        find.text('A senha deve ter pelo menos 8 caracteres.'),
        findsOneWidget,
      );
    });

    testWidgets('Rejeita senhas diferentes', (tester) async {
      await openScreen(tester, '/register');

      await fillRegister(tester, confirmation: 'Outra@123');

      await tapText(tester, 'Criar conta');

      expect(find.text('As senhas não coincidem.'), findsOneWidget);
    });

    testWidgets('Cadastro válido solicita confirmação', (tester) async {
      await openScreen(tester, '/register');

      await fillRegister(tester);

      await tapText(tester, 'Criar conta');

      expect(find.text('Verifique seu e-mail'), findsOneWidget);

      expect(find.text('novo@example.com'), findsOneWidget);

      expect(repository.isAuthenticated, isFalse);
    });

    testWidgets('Permite reenviar confirmação', (tester) async {
      await openScreen(tester, '/register');

      await fillRegister(tester);

      await tapText(tester, 'Criar conta');

      await tapText(tester, 'Reenviar confirmação');

      expect(repository.confirmationEmailRequested, isTrue);
    });
  });

  group('Formulário de recuperação', () {
    testWidgets('Exibe campo de e-mail', (tester) async {
      await openScreen(tester, '/forgot-password');

      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('Valida e-mail obrigatório', (tester) async {
      await openScreen(tester, '/forgot-password');

      await tapText(tester, 'Enviar link de recuperação');

      expect(find.text('Informe seu e-mail.'), findsOneWidget);
    });

    testWidgets('Rejeita e-mail inválido', (tester) async {
      await openScreen(tester, '/forgot-password');

      await tester.enterText(find.byType(TextFormField), 'email-invalido');

      await tapText(tester, 'Enviar link de recuperação');

      expect(find.text('Informe um e-mail válido.'), findsOneWidget);
    });

    testWidgets('Solicita recuperação de senha', (tester) async {
      await openScreen(tester, '/forgot-password');

      await tester.enterText(find.byType(TextFormField), 'teste@example.com');

      await tapText(tester, 'Enviar link de recuperação');

      expect(repository.passwordResetRequested, isTrue);

      expect(find.text('Verifique seu e-mail'), findsOneWidget);
    });

    testWidgets('Permite retornar ao login', (tester) async {
      await openScreen(tester, '/forgot-password');

      await tapText(tester, 'Voltar ao login');

      expect(find.text('Bem-vindo de volta!'), findsOneWidget);
    });
  });
}
