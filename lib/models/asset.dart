class Asset {
  final int? id;
  final String name;
  final double amount;
  final String category; // 'cash', 'stock', 'fund', 'real_estate', 'crypto', 'other'
  final String? note;
  final DateTime updatedAt;
  final DateTime createdAt;

  Asset({
    this.id,
    required this.name,
    required this.amount,
    required this.category,
    this.note,
    DateTime? updatedAt,
    DateTime? createdAt,
  })  : updatedAt = updatedAt ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'amount': amount,
    'category': category,
    'note': note,
    'updated_at': updatedAt.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
  };

  factory Asset.fromMap(Map<String, dynamic> map) => Asset(
    id: map['id'] as int?,
    name: map['name'] as String,
    amount: (map['amount'] as num).toDouble(),
    category: map['category'] as String,
    note: map['note'] as String?,
    updatedAt: DateTime.parse(map['updated_at'] as String),
    createdAt: DateTime.parse(map['created_at'] as String),
  );

  Asset copyWith({
    int? id,
    String? name,
    double? amount,
    String? category,
    String? note,
    DateTime? updatedAt,
    DateTime? createdAt,
  }) => Asset(
    id: id ?? this.id,
    name: name ?? this.name,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    note: note ?? this.note,
    updatedAt: updatedAt ?? this.updatedAt,
    createdAt: createdAt ?? this.createdAt,
  );
}
