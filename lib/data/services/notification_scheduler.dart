import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:quran_app/data/models/prayer_model.dart';

/// Schedules and cancels prayer notifications. Deliberately separate from
/// [PrayerController]: the controller drives the *displayed* countdown every
/// second, which has nothing to do with the OS alarms that actually fire
/// when the app isn't running. This service only needs to be called again
/// when the underlying data changes — new day, new location, new method, or
/// the user toggling a prayer's reminder.
abstract class PrayerNotificationScheduler {
  Future<void> initialize();

  /// (Re)schedules every enabled notification for [today] and [tomorrow],
  /// replacing whatever was scheduled before. Call this once after prayer
  /// times are computed or recomputed, and whenever [prefs] changes.
  Future<void> scheduleAll({
    required DailyPrayerTimes today,
    required DailyPrayerTimes tomorrow,
    required Map<PrayerName, PrayerNotificationPref> prefs,
  });

  Future<void> cancelAll();
}

class LocalPrayerNotificationScheduler implements PrayerNotificationScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channel = AndroidNotificationDetails(
    'prayer_times',
    'Prayer Times',
    channelDescription: 'Alerts for the five daily prayers',
    importance: Importance.high,
    priority: Priority.high,
  );

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(await _localTimeZoneName()));

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        ),
      ),
    );

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.requestNotificationsPermission();

    // Android 12+ (API 31+) gates exact alarms behind this separate
    // permission. Not auto-granted on Android 14 (API 34+); this opens
    // the system "Alarms & reminders" settings screen for the user.
    await androidPlugin?.requestExactAlarmsPermission();

    _initialized = true;
  }

  /// `timezone` needs an IANA name (e.g. "Asia/Karachi"), which Dart's core
  /// `DateTime` doesn't expose. Falling back to UTC keeps scheduling correct
  /// in absolute terms even if the label is off; add `flutter_timezone` here
  /// if you need the exact local zone name.
  Future<String> _localTimeZoneName() async => 'UTC';

  @override
  Future<void> scheduleAll({
    required DailyPrayerTimes today,
    required DailyPrayerTimes tomorrow,
    required Map<PrayerName, PrayerNotificationPref> prefs,
  }) async {
    await initialize();
    await cancelAll();

    for (final (dayOffset, day) in [(0, today), (1, tomorrow)]) {
      for (final slot in day.slots) {
        final pref = prefs[slot.name] ?? PrayerNotificationPref.defaultPref;
        if (!pref.enabled) continue;

        final index = PrayerName.values.indexOf(slot.name);
        await _scheduleOne(
          id: dayOffset * 10 + index,
          title: '${slot.name.label} Prayer',
          body: 'It is now time for ${slot.name.label}.',
          time: slot.time,
        );

        if (pref.minutesBefore > 0) {
          await _scheduleOne(
            id: 100 + dayOffset * 10 + index,
            title: '${slot.name.label} in ${pref.minutesBefore} min',
            body: '${slot.name.label} will begin shortly.',
            time: slot.time.subtract(Duration(minutes: pref.minutesBefore)),
          );
        }
      }
    }
  }

  Future<void> _scheduleOne({
    required int id,
    required String title,
    required String body,
    required DateTime time,
  }) async {
    if (time.isBefore(DateTime.now())) return; // don't schedule into the past

    final scheduledDate = tz.TZDateTime.from(time, tz.local);
    const details = NotificationDetails(
      android: _channel,
      iOS: DarwinNotificationDetails(),
    );

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } on PlatformException catch (e) {
      if (e.code == 'exact_alarms_not_permitted') {
        // User hasn't granted (or has revoked) exact-alarm access. Fall
        // back to an inexact alarm rather than dropping the reminder —
        // prayer notifications can tolerate a few minutes' drift.
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } else {
        rethrow;
      }
    }
  }

  @override
  Future<void> cancelAll() async {
    // IDs 0–4 and 10–14 are at-time notifications for today/tomorrow; 100–114
    // are their "before" reminders. Cancelling this fixed range is cheaper
    // and more reliable than tracking which IDs were last scheduled.
    for (var id = 0; id < 15; id++) {
      await _plugin.cancel(id: id);
      await _plugin.cancel(id: 100 + id);
    }
  }
}