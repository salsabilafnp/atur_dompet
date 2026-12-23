class BudgetSetting {
  final String userId;
  final double monthlyBudget;
  final DateTime? updatedAt;

  BudgetSetting({
    required this.userId,
    required this.monthlyBudget,
    this.updatedAt,
  });

  factory BudgetSetting.fromJson(Map<String, dynamic> json) {
    return BudgetSetting(
      userId: json['user_id'] as String,
      monthlyBudget: (json['monthly_budget'] as num).toDouble(),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );
  }
}
