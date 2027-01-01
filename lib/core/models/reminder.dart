enum ReminderRepeat { once, daily, weekly, monthly }

class Reminder {
  final int id;
  final String title;
  final String note;
  final DateTime dateTime;
  final ReminderRepeat repeat;
  final List<int> weekdays; // weekly: 1 = Senin ... 7 = Minggu
  final bool isActive;

  const Reminder({
    required this.id,
    required this.title,
    this.note = '',
    required this.dateTime,
    this.repeat = ReminderRepeat.daily,
    this.weekdays = const [],
    this.isActive = true,
  });

  int get slotCount => repeat == ReminderRepeat.weekly ? weekdays.length : 1;

  bool get isExpired =>
      repeat == ReminderRepeat.once && !dateTime.isAfter(DateTime.now());

  Reminder copyWith({bool? isActive}) => Reminder(
    id: id,
    title: title,
    note: note,
    dateTime: dateTime,
    repeat: repeat,
    weekdays: weekdays,
    isActive: isActive ?? this.isActive,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'note': note,
    'dateTime': dateTime.toIso8601String(),
    'repeat': repeat.name,
    'weekdays': weekdays,
    'isActive': isActive,
  };

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
    id: json['id'] as int,
    title: json['title'] as String,
    note: json['note'] as String? ?? '',
    dateTime: DateTime.parse(json['dateTime'] as String),
    repeat: ReminderRepeat.values.byName(json['repeat'] as String),
    weekdays: List<int>.from(json['weekdays'] as List? ?? const []),
    isActive: json['isActive'] as bool? ?? true,
  );
}
