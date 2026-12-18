
# Módulo de Transações — FinanTrack

## 1. Visão geral

O módulo de transações é responsável pelo gerenciamento
das movimentações financeiras dos usuários do FinanTrack.

Permite cadastrar, consultar, editar, excluir, pesquisar
e filtrar receitas e despesas, com persistência em um
banco de dados PostgreSQL disponibilizado pelo Supabase.

As movimentações alimentam automaticamente os indicadores
financeiros apresentados no dashboard.

## 2. Funcionalidades

- Cadastro de receitas e despesas.
- Edição de transações existentes.
- Exclusão mediante confirmação.
- Associação com categorias financeiras.
- Registro de data e observações.
- Pesquisa por descrição e observações.
- Filtro por tipo de movimentação.
- Filtro por categoria.
- Filtro por intervalo de datas.
- Totalização de receitas e despesas.
- Cálculo de saldo financeiro.
- Cálculo da taxa de economia.
- Atualização automática do dashboard.
- Interface responsiva.
- Suporte aos temas claro e escuro.
- Tratamento de erros em português.
- Proteção contra acesso indevido entre usuários.

## 3. Tecnologias utilizadas

| Tecnologia | Finalidade |
|---|---|
| Flutter | Interface multiplataforma |
| Dart | Linguagem de programação |
| Riverpod | Gerenciamento de estado |
| Supabase | Backend e autenticação |
| PostgreSQL | Persistência dos dados |
| Row Level Security | Segurança em nível de registro |
| fl_chart | Visualização dos indicadores |
| intl | Formatação monetária e de datas |
| Flutter Test | Testes unitários e de widgets |
| Integration Test | Testes com o backend real |

## 4. Arquitetura

O módulo utiliza uma arquitetura organizada por
funcionalidades, com separação de responsabilidades
entre domínio, acesso aos dados e apresentação.

### 4.1. Estrutura de diretórios

```text
lib/features/
├── transactions/
│   ├── domain/
│   │   ├── models/
│   │   ├── repositories/
│   │   └── utils/
│   ├── data/
│   │   └── repositories/
│   └── presentation/
│       ├── providers/
│       ├── screens/
│       ├── widgets/
│       └── transactions_screen.dart
├── categories/
│   ├── domain/
│   │   ├── models/
│   │   └── repositories/
│   ├── data/
│   │   └── repositories/
│   └── presentation/
│       └── providers/
└── dashboard/
    ├── domain/
    │   ├── models/
    │   └── services/
    ├── data/
    └── presentation/
        ├── providers/
        └── widgets/
```

### 4.2. Fluxo de dados

```mermaid
flowchart TD
    A[Interface Flutter] --> B[Riverpod Providers]
    B --> C[Transaction Repository]
    C --> D[Supabase Repository]
    D --> E[Supabase API]
    E --> F[PostgreSQL]
    F --> G[Row Level Security]
    G --> E
    E --> D
    D --> B
    B --> H[Dashboard]
    B --> I[Lista de transações]
```

### 4.3. Camada de domínio

Contém os modelos financeiros, contratos dos
repositórios e regras de validação.

Essa camada mantém as principais regras de negócio
independentes da interface gráfica.

### 4.4. Camada de dados

Implementa os contratos dos repositórios e realiza
a comunicação com o Supabase.

### 4.5. Camada de apresentação

Responsável pelos componentes visuais, formulários,
filtros, estados de carregamento, mensagens de erro
e interação com o usuário.

## 5. Modelos de domínio

| Modelo | Responsabilidade |
|---|---|
| FinancialTransaction | Representação de uma transação persistida |
| TransactionInput | Dados utilizados no cadastro e edição |
| TransactionType | Identificação de receita ou despesa |
| TransactionFilter | Critérios de pesquisa e filtragem |
| TransactionSummary | Totalizadores financeiros |
| FinancialCategory | Representação de categoria financeira |
| DashboardData | Dados consolidados do dashboard |
| FinancialSummary | Resumo financeiro mensal e acumulado |

## 6. Precisão monetária

Os valores monetários são representados internamente
em centavos, utilizando números inteiros.

Exemplos:

| Valor monetário | Representação interna |
|---|---:|
| R$ 0,01 | 1 |
| R$ 10,50 | 1050 |
| R$ 125,50 | 12550 |
| R$ 7.500,00 | 750000 |

Essa estratégia reduz problemas de arredondamento
durante a realização dos cálculos financeiros.

No PostgreSQL, os valores são armazenados utilizando
o tipo NUMERIC(14,2).

A conversão entre centavos e valores decimais ocorre
nas fronteiras de comunicação e apresentação.

## 7. Persistência de dados

### 7.1. Tabela transactions

| Campo | Tipo |
|---|---|
| id | UUID |
| user_id | UUID |
| category_id | UUID |
| description | TEXT |
| amount | NUMERIC(14,2) |
| type | TEXT |
| transaction_date | DATE |
| notes | TEXT |
| created_at | TIMESTAMPTZ |
| updated_at | TIMESTAMPTZ |

### 7.2. Relacionamentos

```mermaid
erDiagram
    PROFILES ||--o{ CATEGORIES : possui
    PROFILES ||--o{ TRANSACTIONS : registra
    CATEGORIES ||--o{ TRANSACTIONS : classifica

    PROFILES {
        uuid id PK
        text full_name
        varchar currency
    }

    CATEGORIES {
        uuid id PK
        uuid user_id FK
        text name
        text type
        text icon
        text color
        boolean is_default
    }

    TRANSACTIONS {
        uuid id PK
        uuid user_id FK
        uuid category_id FK
        text description
        numeric amount
        text type
        date transaction_date
        text notes
        timestamptz created_at
        timestamptz updated_at
    }
```

Uma chave estrangeira composta garante que a categoria
associada à transação pertença ao mesmo usuário e seja
compatível com o tipo de movimentação.

## 8. Repositórios

### 8.1. TransactionRepository

Contrato responsável pelas operações financeiras.

| Método | Responsabilidade |
|---|---|
| getTransactions | Consultar e filtrar transações |
| getTransactionById | Consultar uma transação |
| createTransaction | Cadastrar uma transação |
| updateTransaction | Atualizar uma transação |
| deleteTransaction | Excluir uma transação |

### 8.2. CategoryRepository

Contrato responsável pela consulta das categorias.

| Método | Responsabilidade |
|---|---|
| getCategories | Consultar categorias disponíveis |
| getCategoryById | Consultar uma categoria específica |

### 8.3. Paginação

O repositório de transações suporta paginação através
dos parâmetros limit e offset.

A ordenação utiliza:

1. Data da transação, em ordem decrescente.
2. Data de criação, em ordem decrescente.
3. Identificador, em ordem decrescente.

A implementação atual recupera os registros em páginas
de 100 itens para disponibilizar os dados aos providers.

## 9. Gerenciamento de estado

O gerenciamento de estado utiliza Riverpod.

| Provider | Responsabilidade |
|---|---|
| transactionRepositoryProvider | Disponibilizar o repositório |
| transactionsProvider | Carregar as transações |
| visibleTransactionsProvider | Expor dados da sessão atual |
| filteredTransactionsProvider | Aplicar filtros |
| transactionFilterProvider | Gerenciar critérios de pesquisa |
| transactionControllerProvider | Executar operações CRUD |
| transactionSummaryProvider | Consolidar valores financeiros |
| filteredTransactionSummaryProvider | Consolidar resultados filtrados |
| monthlyTransactionSummaryProvider | Consolidar o mês atual |
| categoriesProvider | Carregar categorias |
| visibleCategoriesProvider | Expor categorias da sessão atual |
| categoriesByTypeProvider | Filtrar categorias por tipo |
| dashboardDataProvider | Consolidar dados do dashboard |

Após operações bem-sucedidas de cadastro, edição ou
exclusão, os providers são invalidados para permitir
a atualização dos dados apresentados.

## 10. Validação de dados

As principais regras de validação incluem:

- Descrição obrigatória.
- Descrição limitada a 150 caracteres.
- Categoria obrigatória.
- Valor monetário superior a zero.
- Respeito ao limite monetário do banco.
- Datas entre os anos de 1900 e 2100.
- Observações limitadas a 1000 caracteres.
- Compatibilidade entre categoria e tipo.
- Intervalos de datas válidos.

O formulário aceita valores monetários no formato
brasileiro, como 125,50 ou 1.250,00.

## 11. Segurança

### 11.1. Autenticação

Todas as operações financeiras exigem uma sessão
autenticada.

O identificador do proprietário é obtido a partir
da sessão atual do Supabase.

### 11.2. Row Level Security

As políticas RLS restringem o acesso aos registros
pertencentes ao usuário autenticado.

A proteção contempla:

- SELECT.
- INSERT.
- UPDATE.
- DELETE.

### 11.3. Isolamento de dados

Os repositórios utilizam filtros explícitos pelo
identificador do proprietário, complementando
as políticas de segurança do banco de dados.

Um usuário não pode consultar, editar ou excluir
transações pertencentes a outra conta.

### 11.4. Proteção durante alterações de sessão

Os providers observam mudanças de autenticação.

Os formulários e operações assíncronas verificam
a identidade da sessão para evitar a exposição
de dados pertencentes a uma sessão anterior.

### 11.5. Registros inexistentes ou inacessíveis

As operações de edição e exclusão utilizam o retorno
em formato de lista fornecido pelo PostgREST.

Quando nenhum registro é afetado, o repositório
retorna um StateError com a mensagem:

Transação não encontrada.

O comportamento é equivalente para registros
inexistentes e registros inacessíveis.

Essa abordagem evita revelar a existência de
registros pertencentes a outros usuários.

## 12. Integração com o dashboard

O dashboard utiliza as transações reais do usuário
autenticado.

Os indicadores apresentados incluem:

- Saldo acumulado.
- Receitas do mês.
- Despesas do mês.
- Resultado financeiro mensal.
- Taxa de economia mensal.
- Evolução financeira dos últimos seis meses.
- Distribuição de despesas por categoria.
- Cinco transações mais recentes.

### 12.1. Fórmulas financeiras

Saldo acumulado:

    Saldo = Total de receitas - Total de despesas

Resultado mensal:

    Resultado = Receitas do mês - Despesas do mês

Taxa de economia:

    Taxa = (Resultado mensal / Receitas do mês) * 100

Quando não existem receitas no mês, a interface
apresenta a taxa de economia como indisponível.

### 12.2. Gráficos

O gráfico mensal utiliza uma escala dinâmica,
adaptada aos valores financeiros apresentados.

O gráfico de despesas por categoria apresenta:

- Distribuição percentual.
- Valor total.
- Valores individuais por categoria.
- Ordenação decrescente dos gastos.
- Tratamento de categorias sem movimentação.

### 12.3. Responsividade

Os componentes foram adaptados para diferentes
larguras de tela.

A lista de transações recentes posiciona os valores
monetários abaixo da descrição em telas compactas
e à direita em telas amplas.

Os cartões utilizam estruturas flexíveis para
acomodar valores monetários elevados.

## 13. Tratamento de erros

O TransactionErrorMapper converte exceções técnicas
em mensagens compreensíveis para o usuário.

| Código | Situação |
|---|---|
| 23502 | Campo obrigatório ausente |
| 23503 | Violação de chave estrangeira |
| 23505 | Registro duplicado |
| 23514 | Violação de restrição |
| 22003 | Valor numérico fora do limite |
| 22P02 | Dado inválido |
| 42501 | Permissão insuficiente |
| PGRST116 | Falha na localização do registro |
| PGRST301 | Problema de autenticação |
| PGRST303 | Problema de autenticação |

Também são tratados erros de sessão, argumentos
inválidos e problemas de conectividade.

## 14. Estratégia de testes

O projeto utiliza diferentes níveis de testes.

### 14.1. Testes unitários

Validam modelos, cálculos financeiros, validações,
filtros, conversões e gerenciamento de estado.

### 14.2. Testes de widgets

Validam formulários, estados visuais, componentes
do dashboard, mensagens e responsividade.

### 14.3. Testes SQL

Validam as políticas RLS e o isolamento dos
registros diretamente no PostgreSQL.

### 14.4. Testes de integração

Validam os repositórios reais utilizando contas
de teste autenticadas no Supabase.

Os cenários incluem:

1. Autenticação.
2. Consulta de categorias.
3. Filtro de categorias.
4. Cadastro de transações.
5. Consulta individual.
6. Listagem.
7. Filtro por tipo.
8. Filtro por categoria.
9. Filtro por período.
10. Paginação.
11. Edição.
12. Isolamento entre usuários.
13. Exclusão.
14. Integridade referencial.

Os registros temporários são identificados e
removidos após a execução normal dos testes.

## 15. Resultados dos testes

Resultados consolidados ao final da etapa 9:

| Categoria | Aprovados |
|---|---:|
| Testes Flutter | 431 |
| Verificações SQL de segurança | 29 |
| Teste de integração original | 1 |
| Testes de integração dos repositórios | 14 |
| Total | 475 |

Taxa de aprovação: 100%.

Os resultados representam verificações executadas
em diferentes etapas do desenvolvimento, e não uma
medição percentual de cobertura de código.

## 16. Executando os testes

### Análise estática

```bash
flutter analyze
```

### Testes unitários e de widgets

```bash
flutter test
```

### Testes específicos do dashboard

```bash
flutter test test/features/dashboard/
```

### Integração original

```bash
flutter test integration_test/supabase_integration_test.dart -d windows --dart-define-from-file=config/test.env.json
```

### Integração dos repositórios

```bash
flutter test integration_test/transaction_repository_integration_test.dart -d windows --dart-define-from-file=config/test.env.json
```

Os testes de integração exigem um projeto Supabase
configurado e duas contas exclusivas para testes.

As credenciais não devem ser versionadas.

## 17. Decisões técnicas

| Decisão | Justificativa |
|---|---|
| Valores em centavos | Reduzir erros de arredondamento |
| Repository Pattern | Separar domínio e persistência |
| Riverpod | Gerenciar estados reativos |
| RLS | Proteger registros no banco |
| Chave estrangeira composta | Garantir integridade referencial |
| Paginação | Respeitar limites de consulta |
| Ordenação determinística | Melhorar consistência da paginação |
| Retorno em lista nas mutações | Tratar registros inacessíveis |
| Testes com banco real | Validar comportamento do backend |
| Layout responsivo | Suportar diferentes dispositivos |

## 18. Limitações atuais

- A agregação financeira é realizada no cliente.
- Os providers carregam o histórico em páginas.
- Os filtros da interface são aplicados localmente.
- O carregamento integral do histórico pode exigir
  otimizações para grandes volumes de dados.
- Transações futuras podem integrar o saldo acumulado.
- A referência temporal do dashboard depende da
  atualização dos providers.
- O gerenciamento completo de categorias será
  implementado na próxima etapa.
- A interrupção abrupta dos testes de integração
  pode deixar registros temporários no banco.

## 19. Melhorias futuras

- Cadastro e edição de categorias personalizadas.
- Gerenciamento de categorias existentes.
- Filtros financeiros avançados.
- Relatórios financeiros.
- Exportação de movimentações.
- Metas financeiras.
- Orçamentos mensais.
- Transações recorrentes.
- Agregações financeiras no backend.
- Otimização para grandes volumes de dados.

## 20. Status

Etapa 9 — Módulo de transações.

Implementação funcional concluída.

Testes automatizados aprovados.

Integração com Supabase validada.

Segurança e isolamento de dados validados.

Validação visual e funcional concluída.

Revisão final e publicação da branch pendentes.
