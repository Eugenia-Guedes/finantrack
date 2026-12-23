enum TransactionPeriod {
  all,
  today,
  last7Days,
  last30Days,
  currentMonth,
  previousMonth,
  currentYear,
  custom;

  String get label => switch (this) {
    TransactionPeriod.all => 'Todos os períodos',
    TransactionPeriod.today => 'Hoje',
    TransactionPeriod.last7Days => 'Últimos 7 dias',
    TransactionPeriod.last30Days => 'Últimos 30 dias',
    TransactionPeriod.currentMonth => 'Mês atual',
    TransactionPeriod.previousMonth => 'Mês anterior',
    TransactionPeriod.currentYear => 'Ano atual',
    TransactionPeriod.custom => 'Personalizado',
  };
}
