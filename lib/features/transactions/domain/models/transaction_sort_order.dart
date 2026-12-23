enum TransactionSortOrder {
  newest,
  oldest,
  highestAmount,
  lowestAmount;

  String get label => switch (this) {
    TransactionSortOrder.newest => 'Mais recentes',
    TransactionSortOrder.oldest => 'Mais antigas',
    TransactionSortOrder.highestAmount => 'Maior valor',
    TransactionSortOrder.lowestAmount => 'Menor valor',
  };
}
