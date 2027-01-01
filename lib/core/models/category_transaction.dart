class CategoryTransaction {
  final String id;
  final String? userId;
  final String name;
  final String type; // income, expense, transfer
  final String? icon;
  final String? color;
  final double? monthlyLimit;

  CategoryTransaction({
    required this.id,
    this.userId,
    required this.name,
    required this.type,
    this.icon,
    this.color,
    this.monthlyLimit,
  });

  factory CategoryTransaction.fromJson(Map<String, dynamic> json) {
    return CategoryTransaction(
      id: json['id'] as String,
      userId: json['user_id'] as String?,
      name: json['name'] as String,
      type: json['type'] as String,
      icon: json['icon'] as String?,
      color: json['color'] as String?,
      monthlyLimit: (json['monthly_limit'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'icon': icon,
      'color': color,
      'monthly_limit': monthlyLimit,
    };
  }

  bool get hasLimit => monthlyLimit != null && monthlyLimit! > 0;
}
