class SavingsGoal {
  final int? id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final String icon;
  final int colorValue;
  final DateTime targetDate;
  final DateTime createdAt;
  final int isCompleted;

  SavingsGoal({
    this.id,
    required this.name,
    required this.targetAmount,
    this.currentAmount = 0,
    this.icon = '🎯',
    this.colorValue = 0xFF6750A4,
    required this.targetDate,
    DateTime? createdAt,
    this.isCompleted = 0,
  }) : createdAt = createdAt ?? DateTime.now();

  double get progress => targetAmount > 0 ? (currentAmount / targetAmount).clamp(0.0, 1.0) : 0;
  double get remaining => targetAmount - currentAmount;
  int get daysLeft => targetDate.difference(DateTime.now()).inDays;

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'target_amount': targetAmount,
    'current_amount': currentAmount,
    'icon': icon,
    'color_value': colorValue,
    'target_date': targetDate.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
    'is_completed': isCompleted,
  };

  factory SavingsGoal.fromMap(Map<String, dynamic> map) => SavingsGoal(
    id: map['id'] as int?,
    name: map['name'] as String,
    targetAmount: (map['target_amount'] as num).toDouble(),
    currentAmount: (map['current_amount'] as num).toDouble(),
    icon: map['icon'] as String? ?? '🎯',
    colorValue: map['color_value'] as int? ?? 0xFF6750A4,
    targetDate: DateTime.parse(map['target_date'] as String),
    createdAt: DateTime.parse(map['created_at'] as String),
    isCompleted: map['is_completed'] as int? ?? 0,
  );

  SavingsGoal copyWith({
    int? id,
    String? name,
    double? targetAmount,
    double? currentAmount,
    String? icon,
    int? colorValue,
    DateTime? targetDate,
    DateTime? createdAt,
    int? isCompleted,
  }) => SavingsGoal(
    id: id ?? this.id,
    name: name ?? this.name,
    targetAmount: targetAmount ?? this.targetAmount,
    currentAmount: currentAmount ?? this.currentAmount,
    icon: icon ?? this.icon,
    colorValue: colorValue ?? this.colorValue,
    targetDate: targetDate ?? this.targetDate,
    createdAt: createdAt ?? this.createdAt,
    isCompleted: isCompleted ?? this.isCompleted,
  );
}
