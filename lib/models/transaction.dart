enum TransactionType { income, expense }

String transactionTypeToString(TransactionType type) =>
    type == TransactionType.income ? 'income' : 'expense';

TransactionType stringToTransactionType(String s) =>
    s == 'income' ? TransactionType.income : TransactionType.expense;

class Transaction {
  final int? id;
  final TransactionType type;
  final double amount;
  final String category;
  final String? note;
  final DateTime date;
  final DateTime createdAt;

  Transaction({
    this.id,
    required this.type,
    required this.amount,
    required this.category,
    this.note,
    DateTime? date,
    DateTime? createdAt,
  })  : date = date ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  bool get isIncome => type == TransactionType.income;

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'type': transactionTypeToString(type),
    'amount': amount,
    'category': category,
    'note': note,
    'date': date.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
  };

  factory Transaction.fromMap(Map<String, dynamic> map) => Transaction(
    id: map['id'] as int?,
    type: stringToTransactionType(map['type'] as String),
    amount: (map['amount'] as num).toDouble(),
    category: map['category'] as String,
    note: map['note'] as String?,
    date: DateTime.parse(map['date'] as String),
    createdAt: DateTime.parse(map['created_at'] as String),
  );
}
