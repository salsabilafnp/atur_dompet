class TransactionLog {
  final String id;
  final String? transactionId;
  final String userId;
  final String action; // 'create', 'update', 'delete', 'rollback'
  final Map<String, dynamic>? oldValue;
  final Map<String, dynamic>? newValue;
  final String? note;
  final DateTime createdAt;

  TransactionLog({
    required this.id,
    this.transactionId,
    required this.userId,
    required this.action,
    this.oldValue,
    this.newValue,
    this.note,
    required this.createdAt,
  });

  factory TransactionLog.fromJson(Map<String, dynamic> json) {
    return TransactionLog(
      id: json['id'] as String,
      transactionId: json['transaction_id'] as String?,
      userId: json['user_id'] as String,
      action: json['action'] as String,
      oldValue: json['old_value'] == null
          ? null
          : Map<String, dynamic>.from(json['old_value'] as Map),
      newValue: json['new_value'] == null
          ? null
          : Map<String, dynamic>.from(json['new_value'] as Map),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  // Helper: title transaksi (dari new_value, fallback ke old_value)
  String get displayTitle {
    final value = newValue ?? oldValue;
    return (value?['title'] as String?)?.trim().isNotEmpty == true
        ? value!['title'] as String
        : '(Tanpa judul)';
  }

  double? get oldAmount => (oldValue?['amount'] as num?)?.toDouble();
  double? get newAmount => (newValue?['amount'] as num?)?.toDouble();

  bool get canRollback =>
      (action == 'update' && newValue != null || action == 'delete') &&
      transactionId != null &&
      oldValue != null;
}
