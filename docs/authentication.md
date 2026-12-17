
# Autenticação — FinanTrack

## Visão geral

O FinanTrack utiliza Supabase Auth para autenticação
e gerenciamento de sessões, integrado ao Flutter,
Riverpod e GoRouter.

A arquitetura separa as responsabilidades entre
as camadas de domínio, dados e apresentação.

## Tecnologias

- Flutter
- Dart
- Supabase Auth
- PostgreSQL
- Riverpod
- GoRouter
- Flutter Test

## Funcionalidades implementadas

- Cadastro de usuários.
- Confirmação de e-mail.
- Login com e-mail e senha.
- Recuperação de senha por e-mail.
- Redefinição de senha.
- Reenvio de confirmação de cadastro.
- Persistência de sessão.
- Proteção de rotas.
- Perfil do usuário.
- Logout com confirmação.
- Validação de formulários.
- Tratamento de erros em português.
- Indicadores de carregamento.
- Interface responsiva.

## Arquitetura

```text
lib/features/auth/
├── data/
│   └── repositories/
│       ├── auth_error_mapper.dart
│       └── supabase_auth_repository.dart
├── domain/
│   ├── models/
│   │   └── auth_user.dart
│   ├── repositories/
│   │   └── auth_repository.dart
│   └── utils/
│       └── auth_validators.dart
└── presentation/
    ├── providers/
    │   ├── auth_provider.dart
    │   └── auth_session_provider.dart
    ├── screens/
    │   ├── auth_loading_screen.dart
    │   ├── login_screen.dart
    │   ├── register_screen.dart
    │   ├── forgot_password_screen.dart
    │   └── reset_password_screen.dart
    └── widgets/
        ├── auth_layout.dart
        ├── auth_text_field.dart
        └── auth_button.dart
```

## Camada de domínio

### AuthUser

Modelo que representa o usuário autenticado,
independentemente da implementação do Supabase.

Contém:

- Identificador.
- E-mail.
- Nome completo.
- URL do avatar.
- Estado de verificação do e-mail.
- Nome de exibição.
- Iniciais do usuário.

### AuthRepository

Contrato responsável por definir as operações
de autenticação utilizadas pela aplicação.

Essa abstração permite substituir o repositório
real por uma implementação simulada durante
os testes automatizados.

### AuthValidators

Centraliza as regras de validação dos formulários.

A senha deve possuir:

- Pelo menos oito caracteres.
- Uma letra maiúscula.
- Uma letra minúscula.
- Um número.
- Um caractere especial.

Essas validações são aplicadas no cliente.
As políticas do servidor também devem ser
configuradas adequadamente.

## Camada de dados

### SupabaseAuthRepository

Implementa o contrato AuthRepository utilizando
o SDK oficial do Supabase.

Responsabilidades:

- Autenticar usuários.
- Criar novas contas.
- Encerrar sessões locais.
- Observar alterações de autenticação.
- Observar eventos de recuperação de senha.
- Solicitar recuperação de senha.
- Atualizar senhas.
- Reenviar confirmações de cadastro.

### AuthErrorMapper

Converte erros técnicos de autenticação em
mensagens compreensíveis para o usuário.

## Gerenciamento de estado

O Riverpod é utilizado para gerenciar:

- Repositório de autenticação.
- Usuário atual.
- Estado da sessão.
- Operações assíncronas.
- Indicadores de carregamento.
- Mensagens de erro.
- Modo de recuperação de senha.

### Estados da sessão

| Estado | Descrição |
|---|---|
| loading | Verificação da sessão |
| unauthenticated | Usuário não autenticado |
| authenticated | Usuário autenticado |
| passwordRecovery | Recuperação de senha |
| error | Erro na verificação da sessão |

## Proteção de rotas

O GoRouter controla os redirecionamentos
de acordo com o estado da autenticação.

### Rotas públicas

- /login
- /register
- /forgot-password

### Rotas especiais

- /loading
- /reset-password

A rota de redefinição de senha exige uma sessão
válida e o estado de recuperação ativo.

### Rotas protegidas

- /
- /transactions
- /reports
- /goals
- /budgets
- /settings

Usuários não autenticados são redirecionados
para a tela de login.

A proteção de rotas é um controle de interface.
A autorização dos dados é realizada no servidor
por meio das políticas Row Level Security.

## Cadastro de usuários

O cadastro utiliza Supabase Auth.

Após a criação de um usuário, os triggers
do PostgreSQL criam automaticamente:

- Um perfil financeiro.
- A moeda padrão BRL.
- Seis categorias de receitas.
- Doze categorias de despesas.

Total: 18 categorias financeiras iniciais.

## Recuperação de senha

O usuário solicita um link de recuperação
informando seu endereço de e-mail.

O Supabase envia um link temporário.

Após a validação do link, a aplicação recebe
o evento de recuperação e direciona o usuário
para a tela de redefinição de senha.

Após a atualização, a sessão local é encerrada
e o usuário pode entrar com a nova senha.

### Observação sobre PKCE

Durante o desenvolvimento web, o link deve ser
aberto preferencialmente no mesmo navegador
e perfil em que a recuperação foi solicitada.

O fluxo PKCE depende de informações armazenadas
localmente para realizar a troca segura do código.

A abertura em outro navegador pode resultar
em falha na validação da sessão.

## Configuração do Supabase

Para o ambiente local de desenvolvimento:

- Site URL: http://localhost:8081
- Redirect URL: http://localhost:8081
- Redirect URL adicional: http://localhost:8081/**

A autenticação por e-mail e a confirmação
de cadastro devem estar habilitadas.

O serviço SMTP padrão do Supabase possui
restrições de envio e destinatários.

Para produção, recomenda-se configurar
um serviço SMTP próprio e restringir
as URLs de redirecionamento.

## Segurança

- Autenticação gerenciada pelo Supabase.
- Sessões gerenciadas pelo SDK oficial.
- Row Level Security no PostgreSQL.
- Isolamento dos dados por usuário.
- Proteção de rotas na interface.
- Validação dos formulários.
- Tratamento de erros de autenticação.
- Logout local com confirmação.
- Arquivos locais de configuração ignorados pelo Git.

Chaves administrativas, senhas, tokens e
credenciais privadas não devem ser versionados.

## Executando o projeto

Configure o arquivo local:

config/env.json

Execute:

```bash
flutter pub get
flutter run -d edge --web-port=8081 \
  --dart-define-from-file=config/env.json
```

No PowerShell, execute o comando flutter run
em uma única linha.

## Testes automatizados

A autenticação utiliza FakeAuthRepository
para permitir testes independentes da rede.

A cobertura inclui:

- Modelo AuthUser.
- Validadores.
- Mapeamento de erros.
- Controller de autenticação.
- Estados da sessão.
- Proteção de rotas.
- Formulários de login.
- Formulários de cadastro.
- Recuperação de senha.
- Redefinição de senha.
- Perfil do usuário.
- Encerramento de sessão.

### Resultados acumulados do projeto

| Categoria | Total |
|---|---:|
| Testes Flutter | 137 |
| Verificações SQL de segurança | 29 |
| Teste de integração Supabase | 1 |
| Total | 167 |

### Executar testes

```bash
flutter analyze
flutter test
```

## Validações manuais realizadas

- Cadastro real.
- Recebimento de e-mail de confirmação.
- Confirmação de cadastro.
- Criação automática de perfil e categorias.
- Login real.
- Persistência de sessão.
- Logout real.
- Recebimento do link de recuperação.
- Redefinição real de senha.
- Rejeição da senha anterior.
- Login com a nova senha.

## Limitações e melhorias futuras

- Edição do perfil do usuário.
- Alteração da moeda padrão.
- Persistência das preferências de tema.
- Autenticação multifator.
- Autenticação por provedores externos.
- Configuração de SMTP para produção.
- Ampliação dos testes de inicialização por links.
- Configuração das URLs definitivas de produção.

## Próxima etapa

Implementação do gerenciamento de transações
financeiras com persistência real no PostgreSQL,
substituindo progressivamente os dados
demonstrativos do dashboard.
