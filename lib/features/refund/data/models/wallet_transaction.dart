enum TransactionType {
  credit,
  debit,
}

class WalletTransaction {
  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final TransactionType type;
  final DateTime date;
  final String? relatedCaseId;

  const WalletTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.type,
    required this.date,
    this.relatedCaseId,
  });

  bool get isCredit => type == TransactionType.credit;
}
