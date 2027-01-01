import 'dart:developer';

import 'package:atur_dompet/core/models/reminder.dart';
import 'package:atur_dompet/core/repositories/reminder_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  final _repo = ReminderRepository();
  Future<void> _queue = Future.value();

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  Future<void> init() async {
    if (!isSupported) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_reminder'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );

    // Login/buka app: jadwalkan ulang. Logout: batalkan semua.
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.initialSession ||
          data.event == AuthChangeEvent.signedIn ||
          data.event == AuthChangeEvent.signedOut) {
        sync().catchError((Object e) => log('Sync reminder gagal: $e'));
      }
    });
  }

  Future<bool> hasPermission() async {
    if (!isSupported) return false;
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _android?.areNotificationsEnabled() ?? false;
    }
    return (await _ios?.checkPermissions())?.isEnabled ?? false;
  }

  Future<bool> requestPermission() async {
    if (!isSupported) return false;
    if (defaultTargetPlatform == TargetPlatform.android) {
      await _android?.requestNotificationsPermission();
    } else {
      await _ios?.requestPermissions(alert: true, badge: true, sound: true);
    }
    return hasPermission();
  }

  /// Samakan jadwal di OS dengan data user yang sedang login.
  Future<void> sync() {
    final next = _queue.then((_) => _sync());
    _queue = next.catchError((Object _) {});
    return next;
  }

  Future<void> _sync() async {
    if (!isSupported) return;
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    await _plugin.cancelAll();

    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null || !await hasPermission()) return;

    for (final reminder in await _repo.getAll(userId)) {
      if (reminder.isActive) await _schedule(reminder);
    }
  }

  Future<void> _schedule(Reminder r) async {
    final now = tz.TZDateTime.now(tz.local);
    final t = r.dateTime;
    tz.TZDateTime at(int year, int month, int day) =>
        tz.TZDateTime(tz.local, year, month, day, t.hour, t.minute);

    Future<void> add(int slot, tz.TZDateTime date, DateTimeComponents? match) =>
        _plugin.zonedSchedule(
          id: r.id * 10 + slot,
          title: r.title,
          body: r.note.isEmpty ? null : r.note,
          scheduledDate: date,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'reminders',
              'Reminder',
              channelDescription: 'Pengingat yang dibuat pengguna',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: match,
        );

    switch (r.repeat) {
      case ReminderRepeat.once:
        final date = at(t.year, t.month, t.day);
        if (date.isAfter(now)) await add(0, date, null);
      case ReminderRepeat.daily:
        var date = at(now.year, now.month, now.day);
        if (!date.isAfter(now)) date = at(now.year, now.month, now.day + 1);
        await add(0, date, DateTimeComponents.time);
      case ReminderRepeat.weekly:
        for (final weekday in r.weekdays) {
          var offset = (weekday - now.weekday) % 7;
          if (!at(now.year, now.month, now.day + offset).isAfter(now)) {
            offset += 7;
          }
          await add(
            weekday,
            at(now.year, now.month, now.day + offset),
            DateTimeComponents.dayOfWeekAndTime,
          );
        }
      case ReminderRepeat.monthly:
        // Lewati bulan yang tidak punya tanggal tersebut.
        var offset = 0;
        var date = at(now.year, now.month, t.day);
        while (date.day != t.day || !date.isAfter(now)) {
          offset++;
          date = at(now.year, now.month + offset, t.day);
        }
        await add(0, date, DateTimeComponents.dayOfMonthAndTime);
    }
  }
}
