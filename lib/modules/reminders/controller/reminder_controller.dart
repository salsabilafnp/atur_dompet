import 'dart:developer';

import 'package:atur_dompet/config/utils/dictionary.dart';
import 'package:atur_dompet/core/components/custom_notification.dart';
import 'package:atur_dompet/core/models/reminder.dart';
import 'package:atur_dompet/core/repositories/reminder_repository.dart';
import 'package:atur_dompet/core/services/notification_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReminderController extends GetxController with WidgetsBindingObserver {
  static const maxSlots = 60; // iOS hanya menyimpan 64 notifikasi tertunda

  final _repo = ReminderRepository();
  final _service = NotificationService.instance;

  final reminders = <Reminder>[].obs;
  final isLoading = true.obs;
  final hasPermission = false.obs;

  String? get _userId => Supabase.instance.client.auth.currentUser?.id;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshPermission();
  }

  Future<void> _load() async {
    try {
      final userId = _userId;
      if (userId != null) reminders.assignAll(await _repo.getAll(userId));
      hasPermission.value =
          await _service.hasPermission() || await _service.requestPermission();
      if (hasPermission.value) await _service.sync();
    } catch (e) {
      log('Gagal memuat reminder: $e');
      CustomNotification.showError(Dictionary.failSetReminder);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _refreshPermission() async {
    final granted = await _service.hasPermission();
    if (granted && !hasPermission.value) await _service.sync();
    hasPermission.value = granted;
  }

  Future<bool> requestPermission() async =>
      hasPermission.value = await _service.requestPermission();

  Future<bool> save({
    int? id,
    required String title,
    required String note,
    required DateTime dateTime,
    required ReminderRepeat repeat,
    required List<int> weekdays,
  }) async {
    final reminder = Reminder(
      id: id ?? await _repo.nextId(),
      title: title.trim(),
      note: note.trim(),
      dateTime: dateTime,
      repeat: repeat,
      weekdays: repeat == ReminderRepeat.weekly
          ? (weekdays.toList()..sort())
          : const [],
    );

    String? error;
    if (reminder.title.isEmpty) {
      error = Dictionary.reminderTitleRequired;
    } else if (repeat == ReminderRepeat.weekly && reminder.weekdays.isEmpty) {
      error = Dictionary.reminderDayRequired;
    } else if (reminder.isExpired) {
      error = Dictionary.reminderPastTime;
    } else if (!_fits(reminder)) {
      error = Dictionary.reminderLimit;
    }
    if (error != null) {
      CustomNotification.showError(error);
      return false;
    }
    if (!await requestPermission()) {
      CustomNotification.showError(Dictionary.reminderPermissionBody);
      return false;
    }

    final list = reminders.toList();
    final index = list.indexWhere((e) => e.id == reminder.id);
    index < 0 ? list.add(reminder) : list[index] = reminder;
    return _persist(list);
  }

  Future<void> toggle(Reminder reminder, bool value) async {
    final updated = reminder.copyWith(isActive: value);
    if (value && (updated.isExpired || !_fits(updated))) {
      CustomNotification.showError(
        updated.isExpired
            ? Dictionary.reminderPastTime
            : Dictionary.reminderLimit,
      );
      return;
    }
    await _persist([
      for (final e in reminders) e.id == reminder.id ? updated : e,
    ]);
  }

  Future<bool> remove(Reminder reminder) =>
      _persist(reminders.where((e) => e.id != reminder.id).toList());

  bool _fits(Reminder candidate) {
    final used = reminders
        .where((e) => e.isActive && !e.isExpired && e.id != candidate.id)
        .fold(0, (sum, e) => sum + e.slotCount);
    return used + candidate.slotCount <= maxSlots;
  }

  Future<bool> _persist(List<Reminder> list) async {
    final userId = _userId;
    if (userId == null) return false;
    try {
      await _repo.saveAll(userId, list);
      reminders.assignAll(list);
      await _service.sync();
      return true;
    } catch (e) {
      log('Gagal menyimpan reminder: $e');
      CustomNotification.showError(Dictionary.failSetReminder);
      return false;
    }
  }
}
