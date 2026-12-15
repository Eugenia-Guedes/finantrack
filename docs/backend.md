
# FinanTrack — Documentação do Backend

## Visão geral

O FinanTrack utiliza o Supabase como plataforma de backend,
integrando autenticação, banco de dados PostgreSQL,
API de dados e políticas de segurança.

## Tecnologias

- Flutter
- Dart
- Supabase Flutter SDK
- Supabase Authentication
- PostgreSQL
- Row Level Security (RLS)
- PL/pgSQL
- Flutter Integration Test

## Arquitetura

Flutter Application
        |
Supabase Flutter SDK
        |
Supabase Authentication
        |
Supabase Data API
        |
Row Level Security
        |
PostgreSQL Database

## Modelagem do banco de dados

| Tabela | Responsabilidade |
|---|---|
| profiles | Informações do usuário |
| categories | Categorias financeiras |
| transactions | Receitas e despesas |
| goals | Metas financeiras |
| budgets | Orçamentos mensais |
| recurring_transactions | Transações recorrentes |

Todas as tabelas possuem Row Level Security habilitado.

## Relacionamentos

- Cada usuário possui um perfil individual.
- Cada perfil possui suas próprias categorias.
- Cada transação pertence a um usuário e a uma categoria.
- Cada meta financeira pertence a um usuário.
- Cada orçamento pertence a um usuário e a uma categoria.
- Cada recorrência pertence a um usuário e a uma categoria.

Chaves estrangeiras compostas garantem a consistência
entre usuários, categorias e tipos de transações.

## Segurança

O banco de dados possui 22 políticas RLS.

As políticas restringem o acesso aos registros de acordo
com a identidade do usuário autenticado.

Usuários não autenticados não possuem acesso às tabelas
financeiras.

As credenciais privadas não são armazenadas no
repositório Git.

A aplicação utiliza exclusivamente a chave pública
do Supabase, sem privilégios administrativos.

## Automação do banco de dados

Foram implementadas quatro funções PostgreSQL:

- set_updated_at
- handle_new_user
- create_default_categories
- handle_new_profile

O banco possui oito triggers responsáveis por:

- Atualização automática de timestamps.
- Criação automática do perfil.
- Criação automática das categorias financeiras.

## Categorias padrão

Cada novo usuário recebe 18 categorias:

### Receitas

- Salário
- Freelance
- Investimentos
- Vendas
- Presentes
- Outras receitas

### Despesas

- Moradia
- Alimentação
- Transporte
- Saúde
- Educação
- Lazer
- Compras
- Assinaturas
- Contas e serviços
- Impostos
- Viagens
- Outras despesas

## Migrations

Os scripts SQL estão organizados em:

supabase/migrations/

- 001_initial_schema.sql
- 002_row_level_security.sql
- 003_database_functions.sql
- 004_default_categories.sql

Os scripts devem ser executados na ordem apresentada.

Nesta etapa, as migrations foram aplicadas manualmente
pelo SQL Editor do Supabase.

## Configuração do ambiente

Copie:

config/env.example.json

Para:

config/env.json

Preencha a URL do projeto e a chave pública do Supabase.

O arquivo local está protegido pelo .gitignore.

## Executar a aplicação

flutter pub get

flutter run -d edge --dart-define-from-file=config/env.json

## Testes automatizados

### Testes Flutter

flutter test

### Análise estática

flutter analyze

### Testes de segurança SQL

Os scripts estão disponíveis em:

supabase/tests/

- 001_rls_security_test.sql
- 002_extended_rls_test.sql

Os testes utilizam dois usuários previamente cadastrados:

- teste1@example.com
- teste2@example.com

Execute os scripts pelo SQL Editor do Supabase.

As alterações temporárias são descartadas por ROLLBACK.

### Teste de integração

Copie:

config/test.env.example.json

Para:

config/test.env.json

Configure as credenciais dos usuários de teste.

Execute:

flutter test integration_test/supabase_integration_test.dart -d windows --dart-define-from-file=config/test.env.json

O teste valida:

- Inicialização do Supabase.
- Autenticação de usuários.
- Recuperação de sessão.
- Consulta de perfis.
- Consulta de categorias.
- Isolamento entre usuários.
- Inserção de transações.
- Consulta de transações.
- Atualização de transações.
- Exclusão de transações.
- Encerramento de sessão.

## Limitações atuais

- O dashboard ainda utiliza dados demonstrativos.
- As telas de autenticação serão implementadas
  na próxima etapa.
- A cobertura de segurança ainda não contempla
  todas as operações possíveis de todas as tabelas.
- As migrations ainda não são gerenciadas
  automaticamente pela Supabase CLI.

## Próximas implementações

- Login e cadastro.
- Recuperação de senha.
- Gerenciamento de sessões.
- Proteção de rotas.
- CRUD de transações.
- Integração do dashboard com dados reais.
- Relatórios financeiros.
- Metas e orçamentos.
- Transações recorrentes.