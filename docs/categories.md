# Categorias financeiras e filtros avançados

## 1. Visão geral

A etapa 10 do FinanTrack implementa o gerenciamento de categorias
financeiras, a personalização visual das categorias e os filtros
avançados de transações.

A implementação utiliza Flutter, Dart, Riverpod, GoRouter,
Supabase e PostgreSQL, seguindo a arquitetura modular do projeto.

## 2. Funcionalidades

### Gerenciamento de categorias

- Listagem de categorias financeiras.
- Cadastro de categorias personalizadas.
- Edição de nome, ícone e cor.
- Exclusão de categorias personalizadas sem vínculos.
- Pesquisa por nome.
- Filtro por tipo de transação.
- Indicadores de quantidade de categorias.
- Identificação de categorias padrão e personalizadas.
- Interface responsiva.
- Suporte aos temas claro e escuro.
- Estados de carregamento, erro e lista vazia.
- Atualização dos dados após operações de cadastro, edição e exclusão.

### Filtros avançados de transações

- Pesquisa por descrição, observações e nome da categoria.
- Filtro por tipo de transação.
- Filtro por categoria.
- Filtro por período.
- Intervalo personalizado de datas.
- Filtro por valor mínimo e máximo.
- Ordenação por data e valor.
- Contador de filtros ativos.
- Limpeza individual e global dos filtros.
- Atualização dos indicadores financeiros conforme os filtros.

## 3. Arquitetura

O módulo de categorias está organizado em três camadas:

    lib/features/categories/
        domain/
            models/
            repositories/
            exceptions/
            utils/
        data/
            repositories/
        presentation/
            providers/
            screens/
            widgets/
            utils/

### Domain

Responsável pelos modelos, contratos, validações e regras
de negócio independentes da interface.

Principais componentes:

- FinancialCategory
- CategoryInput
- CategoryRepository
- CategoryException
- CategoryErrorCode
- CategoryValidators

### Data

Responsável pela comunicação com o Supabase e pelo tratamento
dos erros provenientes do banco de dados.

Principais componentes:

- SupabaseCategoryRepository
- CategoryErrorMapper

### Presentation

Responsável pelo gerenciamento de estado, interação com
o usuário e apresentação das informações.

Principais componentes:

- CategoriesScreen
- CategoryFormScreen
- CategoryController
- CategoryCatalog
- CategoryAvatar
- CategoryListItem
- CategorySummaryCards
- CategoryFilterBar
- CategoryEmptyState
- CategoryIconPicker
- CategoryColorPicker
- DeleteCategoryDialog

## 4. Modelo de categoria

Cada categoria possui os seguintes atributos:

| Campo | Descrição |
| --- | --- |
| id | Identificador único |
| userId | Identificador do proprietário |
| name | Nome da categoria |
| type | Receita ou despesa |
| icon | Identificador do ícone |
| color | Cor hexadecimal |
| isDefault | Identificação de categoria padrão |

O modelo CategoryInput representa os dados utilizados
nas operações de criação e atualização.

O tipo da categoria é informado durante o cadastro e não
pode ser alterado posteriormente.

## 5. Categorias padrão

Cada novo usuário recebe automaticamente 18 categorias:

### Receitas

1. Salário
2. Freelance
3. Investimentos
4. Vendas
5. Presentes
6. Outras receitas

### Despesas

1. Moradia
2. Alimentação
3. Transporte
4. Saúde
5. Educação
6. Lazer
7. Compras
8. Assinaturas
9. Contas e serviços
10. Impostos
11. Viagens
12. Outras despesas

A criação automática é realizada pelo banco de dados,
por meio das funções e triggers implementadas nas migrations.

As categorias padrão podem ser personalizadas, mas não
podem ser excluídas diretamente pelo usuário.

## 6. Regras de negócio

| Regra | Comportamento |
| --- | --- |
| Autenticação | Obrigatória para operações de categorias |
| Nome | Obrigatório, com até 50 caracteres |
| Ícone | Identificador válido, com até 50 caracteres |
| Cor | Formato hexadecimal #RRGGBB |
| Duplicidade | Não permite nomes iguais para o mesmo usuário e tipo |
| Maiúsculas e minúsculas | Não diferenciam nomes para fins de duplicidade |
| Tipos diferentes | Permitem categorias com o mesmo nome |
| Tipo da categoria | Imutável após o cadastro |
| Categoria padrão | Pode ser editada, mas não excluída diretamente |
| Categoria personalizada | Pode ser excluída quando não possui vínculos |
| Propriedade | Cada usuário acessa apenas suas categorias |

As validações são aplicadas na aplicação e, quando
pertinentes, também no banco de dados.

## 7. Persistência e segurança

A migration responsável pelas regras adicionais é:

    supabase/migrations/005_category_management.sql

### Restrições implementadas

- Validação do comprimento do nome.
- Validação de espaços nas extremidades do nome.
- Validação do comprimento e formato do ícone.
- Validação do formato hexadecimal da cor.
- Índice único para nomes normalizados por usuário e tipo.
- Restrição das colunas permitidas para inserção e atualização.
- Proteção contra exclusão direta de categorias padrão.
- Índices auxiliares para vínculos com orçamentos e recorrências.

### Row Level Security

As políticas de RLS restringem o acesso aos registros
pertencentes ao usuário autenticado.

As permissões de coluna impedem alterações indevidas
nos campos de propriedade, tipo e identificação de
categoria padrão.

A proteção não depende exclusivamente da interface Flutter.

### Integridade referencial

Uma categoria vinculada a qualquer um dos seguintes
registros não pode ser excluída:

- Transações financeiras.
- Orçamentos.
- Transações recorrentes.

As chaves estrangeiras do PostgreSQL garantem essa proteção.

## 8. Gerenciamento de estado

O módulo utiliza Riverpod para gerenciamento de estado
e atualização reativa da interface.

Principais providers:

| Provider | Responsabilidade |
| --- | --- |
| categoryRepositoryProvider | Disponibiliza o repositório |
| categoriesProvider | Carrega as categorias |
| visibleCategoriesProvider | Restringe os dados à sessão atual |
| categoriesByTypeProvider | Filtra categorias por tipo |
| categoryControllerProvider | Controla operações de escrita |
| categoryFilterProvider | Gerencia filtros de categorias |
| filteredCategoriesProvider | Disponibiliza categorias filtradas |
| categorySummaryProvider | Calcula indicadores de categorias |

Após operações bem-sucedidas, os dados são invalidados
e carregados novamente.

## 9. Personalização visual

O CategoryCatalog disponibiliza:

- 48 opções de ícones.
- 24 opções de cores.
- Identificadores padronizados.
- Rótulos para apresentação.
- Valores alternativos para ícones ou cores desconhecidos.

A personalização é utilizada na tela de categorias,
nas transações e nas transações recentes do dashboard.

## 10. Navegação

A tela de categorias está disponível na rota:

    /categories

A navegação é integrada ao MainScaffold.

Em telas maiores, a opção está disponível no menu lateral.
Em telas menores, pode ser acessada pelo menu Mais.

O acesso permanece condicionado à autenticação.

## 11. Filtros avançados de transações

### Componentes principais

- TransactionFilter
- TransactionPeriod
- TransactionSortOrder
- TransactionFilterService
- TransactionFilters
- transactionFilterProvider
- filteredTransactionsProvider
- filteredTransactionSummaryProvider

### Períodos disponíveis

- Todos os períodos.
- Hoje.
- Últimos 7 dias.
- Últimos 30 dias.
- Mês atual.
- Mês anterior.
- Ano atual.
- Personalizado.

Os intervalos de datas são inclusivos.

Os períodos predefinidos são calculados a partir
da data de referência utilizada pelo provider.

### Pesquisa

A pesquisa considera:

- Descrição da transação.
- Observações.
- Nome da categoria.

A comparação não diferencia letras maiúsculas e minúsculas.
A pesquisa permanece sensível à acentuação.

### Valores monetários

Os valores são representados internamente em centavos,
evitando erros de precisão nos cálculos financeiros.

O filtro monetário utiliza o valor absoluto da transação.

É possível informar:

- Somente valor mínimo.
- Somente valor máximo.
- Ambos os limites.

Intervalos invertidos e formatos monetários inválidos
são rejeitados.

### Ordenação

- Mais recentes.
- Mais antigas.
- Maior valor.
- Menor valor.

A ordenação possui critérios de desempate determinísticos.

A alteração da ordenação não aumenta o contador
de filtros ativos.

## 12. Integração com o dashboard

As categorias são utilizadas para identificar visualmente
as transações recentes e agrupar despesas.

As alterações de nome, ícone e cor são refletidas
nos componentes dependentes das categorias.

O dashboard mantém seus cálculos financeiros próprios.

Os filtros avançados da tela de transações não alteram
automaticamente o período de referência do dashboard.

## 13. Proteção de sessão

A aplicação possui mecanismos adicionais para impedir
o reaproveitamento indevido de operações iniciadas
em sessões anteriores.

### Cenários protegidos

- Logout durante edição.
- Troca de usuário durante edição.
- Logout com confirmação de exclusão aberta.
- Retorno à conta original após logout.
- Troca de usuário e retorno à conta original.
- Mudança de sessão durante operações assíncronas.
- Mudança de sessão com calendário personalizado aberto.

### Estratégias utilizadas

- Verificação do identificador do usuário.
- Controle de versão da sessão nas telas.
- Invalidação permanente de formulários antigos.
- Verificação do estado mounted.
- Descarte de resultados assíncronos obsoletos.
- Limpeza de filtros e campos após mudança de usuário.
- Filtragem dos dados visíveis conforme a sessão atual.

Essas proteções complementam a autenticação e as políticas
de segurança do Supabase.

Uma operação já enviada ao servidor não é necessariamente
cancelada por uma mudança de sessão. A aplicação impede
que resultados obsoletos sejam aplicados indevidamente
à interface.

## 14. Calendário personalizado

O seletor de intervalo personalizado preserva o período
anterior quando o usuário cancela a seleção.

O estado visual do dropdown é sincronizado com o filtro
efetivamente aplicado.

Resultados de calendários abertos em sessões anteriores
são descartados após mudanças de sessão.

Uma nova seleção pode ser realizada normalmente após
a reautenticação.

## 15. Tratamento de erros

O módulo apresenta mensagens de erro em português
para situações como:

- Usuário não autenticado.
- Categoria não encontrada.
- Nome duplicado.
- Tentativa de alteração do tipo.
- Tentativa de exclusão de categoria padrão.
- Categoria vinculada a outros registros.
- Dados inválidos.
- Alteração de sessão.
- Falhas inesperadas.

O CategoryException permite identificar os erros
por meio de códigos específicos.

## 16. Estratégia de testes

A etapa contempla:

- Testes unitários.
- Testes de modelos.
- Testes de validação.
- Testes de repositories simulados.
- Testes de providers.
- Testes de controllers.
- Testes de widgets.
- Testes de regressão.
- Testes de isolamento de sessão.
- Testes SQL.
- Testes de integração real com Supabase.
- Validação manual da interface.

### Testes Flutter

    flutter test --timeout 60s

### Análise estática

    flutter analyze

### Testes de integração

    flutter test integration_test/supabase_integration_test.dart -d windows --dart-define-from-file=config/test.env.json

    flutter test integration_test/transaction_repository_integration_test.dart -d windows --dart-define-from-file=config/test.env.json

    flutter test integration_test/category_repository_integration_test.dart -d windows --dart-define-from-file=config/test.env.json

### Testes SQL

    supabase/tests/001_rls_security_test.sql
    supabase/tests/002_extended_rls_test.sql
    supabase/tests/003_category_management_test.sql

Os testes SQL são executados em ambiente apropriado
de testes, com rollback dos registros temporários.

## 17. Integração real de categorias

O arquivo:

    integration_test/category_repository_integration_test.dart

contém 19 testes de integração.

| Nº | Cenário |
| --- | --- |
| 01 | Recuperação das categorias padrão |
| 02 | Filtro por tipo |
| 03 | Consulta individual |
| 04 | Cadastro de categoria |
| 05 | Atualização de nome, ícone e cor |
| 06 | Exclusão de categoria personalizada |
| 07 | Bloqueio de nome duplicado |
| 08 | Duplicidade sem distinção de maiúsculas |
| 09 | Nomes iguais em tipos diferentes |
| 10 | Imutabilidade do tipo |
| 11 | Proteção de categoria padrão |
| 12 | Proteção de vínculo com transação |
| 13 | Isolamento da listagem |
| 14 | Bloqueio de consulta alheia |
| 15 | Bloqueio de edição alheia |
| 16 | Bloqueio de exclusão alheia |
| 17 | Bloqueio de operações anônimas |
| 18 | Proteção de vínculo com orçamento |
| 19 | Proteção de vínculo com recorrência |

Os testes utilizam duas contas distintas e registros
temporários identificados por um prefixo exclusivo.

A limpeza remove os registros vinculados antes
de remover as categorias temporárias.

Uma auditoria posterior confirmou ausência de registros
residuais identificados pelo prefixo dos testes.

## 18. Resultados consolidados

Data de referência: 23/12/2026.

| Tipo de verificação | Aprovadas |
| --- | ---: |
| Testes Flutter | 928 |
| Testes SQL | 56 |
| Testes de integração Supabase | 34 |
| Total acumulado | 1018 |

A análise estática não apresentou problemas.

Os números representam verificações aprovadas durante
o desenvolvimento, não uma porcentagem de cobertura
de código.

## 19. Configuração e credenciais

Os testes de integração utilizam:

    config/test.env.json

Variáveis necessárias:

- SUPABASE_URL
- SUPABASE_PUBLISHABLE_KEY
- TEST_USER_EMAIL
- TEST_USER_PASSWORD
- TEST_USER_2_EMAIL
- TEST_USER_2_PASSWORD

O arquivo com credenciais reais não deve ser versionado.

Utilizar o arquivo de exemplo como referência:

    config/test.env.example.json

Não utilizar contas de produção nos testes de integração.

## 20. Limitações e considerações

- A pesquisa permanece sensível à acentuação.
- Os períodos relativos utilizam a data de referência
  disponível no momento da seleção.
- A listagem de categorias não possui paginação própria.
- A pesquisa por nome de categoria depende da disponibilidade
  dos dados de categorias.
- Os testes automatizados do calendário simulam o retorno
  do seletor de datas, complementando a validação manual.
- Os testes de integração dependem de conectividade
  e disponibilidade do Supabase.
- Uma interrupção abrupta pode impedir a limpeza automática
  dos registros temporários.
- Os módulos completos de orçamentos e recorrências serão
  desenvolvidos em etapas posteriores.

## 21. Conclusão

A etapa 10 entrega o gerenciamento de categorias financeiras,
a personalização visual e os filtros avançados de transações.

A implementação estabelece uma base para os próximos
módulos do FinanTrack:

- Relatórios financeiros.
- Metas financeiras.
- Orçamentos.
- Transações recorrentes.

A solução integra interface responsiva, gerenciamento
reativo de estado, persistência real, integridade referencial
e mecanismos complementares de proteção de sessão.