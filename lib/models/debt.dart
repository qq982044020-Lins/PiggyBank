class Debt {
  final int? id;
  final String name;
  final double amount;
  final double interestRate; // 年利率百分比
  final double monthlyPayment;
  final DateTime? payoffDate;
  final String category; // 'mortgage', 'car_loan', 'student_loan', 'credit_card', 'personal', 'other'
  final DateTime updatedAt;
  final DateTime createdAt;

  Debt({
    this.id,
    required this.name,
    required this.amount,
    this.interestRate = 0,
    this.monthlyPayment = 0,
    this.payoffDate,
    required this.category,
    DateTime? updatedAt,
    DateTime? createdAt,
  })  : updatedAt = updatedAt ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  double get yearlyInterest => amount * (interestRate / 100);

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'amount': amount,
    'interest_rate': interestRate,
    'monthly_payment': monthlyPayment,
    'payoff_date': payoffDate?.toIso8601String(),
    'category': category,
    'updated_at': updatedAt.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
  };

  factory Debt.fromMap(Map<String, dynamic> map) => Debt(
    id: map['id'] as int?,
    name: map['name'] as String,
    amount: (map['amount'] as num).toDouble(),
    interestRate: (map['interest_rate'] as num?)?.toDouble() ?? 0,
    monthlyPayment: (map['monthly_payment'] as num?)?.toDouble() ?? 0,
    payoffDate: map['payoff_date'] != null
        ? DateTime.parse(map['payoff_date'] as String)
        : null,
    category: map['category'] as String,
    updatedAt: DateTime.parse(map['updated_at'] as String),
    createdAt: DateTime.parse(map['created_at'] as String),
  );

  Debt copyWith({
    int? id,
    String? name,
    double? amount,
    double? interestRate,
    double? monthlyPayment,
    DateTime? payoffDate,
    String? category,
    DateTime? updatedAt,
    DateTime? createdAt,
  }) => Debt(
    id: id ?? this.id,
    name: name ?? this.name,
    amount: amount ?? this.amount,
    interestRate: interestRate ?? this.interestRate,
    monthlyPayment: monthlyPayment ?? this.monthlyPayment,
    payoffDate: payoffDate ?? this.payoffDate,
    category: category ?? this.category,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
}
