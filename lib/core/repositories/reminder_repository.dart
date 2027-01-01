import 'dart:convert';

import 'package:atur_dompet/core/models/reminder.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReminderRepository {
  static const _counterKey = 'reminder_last_id';
  String _key(String userId) => 'reminders_$userId';

  Future<List<Reminder>> getAll(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(userId));
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Reminder.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAll(String userId, List<Reminder> reminders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key(userId),
      jsonEncode(reminders.map((e) => e.toJson()).toList()),
    );
  }

  Future<int> nextId() async {
    final prefs = await SharedPreferences.getInstance();
    final id = (prefs.getInt(_counterKey) ?? 0) + 1;
    await prefs.setInt(_counterKey, id);
    return id;
  }

  Future<void> clear(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(userId));
  }
}
