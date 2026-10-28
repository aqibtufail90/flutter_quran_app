import 'package:flutter/material.dart';

/// The five obligatory prayers, in daily order. The enum's declaration order
/// doubles as chronological order (`PrayerName.values.indexOf(...)`), which
/// the timeline and next-prayer logic rely on.
enum PrayerName {
  fajr('Fajr', Icons.nights_stay_outlined),
  dhuhr('Dhuhr', Icons.wb_sunny_outlined),
  asr('Asr', Icons.wb_twilight_outlined),
  maghrib('Maghrib', Icons.brightness_4_outlined),
  isha('Isha', Icons.dark_mode_outlined);

  const PrayerName(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// A single prayer's computed time for one day.
@immutable
class PrayerSlot {
  const PrayerSlot(this.name, this.time);

  final PrayerName name;
  final DateTime time;
}

/// All five prayer times for one calendar day (plus sunrise, kept for future
/// use — e.g. a Duha reminder — even though it isn't one of the five).
@immutable
class DailyPrayerTimes {
  const DailyPrayerTimes({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final DateTime date;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  List<PrayerSlot> get slots => [
        PrayerSlot(PrayerName.fajr, fajr),
        PrayerSlot(PrayerName.dhuhr, dhuhr),
        PrayerSlot(PrayerName.asr, asr),
        PrayerSlot(PrayerName.maghrib, maghrib),
        PrayerSlot(PrayerName.isha, isha),
      ];

  DateTime timeOf(PrayerName name) => switch (name) {
        PrayerName.fajr => fajr,
        PrayerName.dhuhr => dhuhr,
        PrayerName.asr => asr,
        PrayerName.maghrib => maghrib,
        PrayerName.isha => isha,
      };
}

/// Where prayer times are calculated for. `label` is what Settings shows;
/// it's set by reverse-geocoding when available and falls back to
/// coordinates, so the location service can stay offline-friendly.
@immutable
class PrayerLocation {
  const PrayerLocation({
    required this.latitude,
    required this.longitude,
    this.label,
  });

  final double latitude;
  final double longitude;
  final String? label;

  String get displayLabel =>
      label ?? '${latitude.toStringAsFixed(2)}, ${longitude.toStringAsFixed(2)}';
}

/// Mirrors the methods the `adhan` package ships (see
/// PrayerCalculator._paramsFor). Kept as our own enum, rather than exposing
/// the package's directly, so the UI and persistence layers don't depend on
/// a third-party type.
enum PrayerCalculationMethod {
  muslimWorldLeague('Muslim World League'),
  egyptian('Egyptian General Authority'),
  karachi('University of Islamic Sciences, Karachi'),
  ummAlQura('Umm al-Qura, Makkah'),
  dubai('Dubai'),
  qatar('Qatar'),
  kuwait('Kuwait'),
  moonsightingCommittee('Moonsighting Committee'),
  singapore('Singapore'),
  northAmerica('ISNA (North America)'),
  turkey('Turkey (Diyanet)'),
  other('Other / Manual');

  const PrayerCalculationMethod(this.label);
  final String label;
}

enum AsrMethod {
  standard('Standard (Shafi, Maliki, Hanbali)'),
  hanafi('Hanafi');

  const AsrMethod(this.label);
  final String label;
}

/// Reminder configuration for one prayer.
@immutable
class PrayerNotificationPref {
  const PrayerNotificationPref({
    required this.enabled,
    this.minutesBefore = 0,
  });

  /// Whether any notification fires for this prayer.
  final bool enabled;

  /// 0 = notify exactly at prayer time. >0 = notify that many minutes
  /// before, in addition to (not instead of) the at-time notification.
  final int minutesBefore;

  PrayerNotificationPref copyWith({bool? enabled, int? minutesBefore}) =>
      PrayerNotificationPref(
        enabled: enabled ?? this.enabled,
        minutesBefore: minutesBefore ?? this.minutesBefore,
      );

  Map<String, dynamic> toJson() =>
      {'enabled': enabled, 'minutesBefore': minutesBefore};

  factory PrayerNotificationPref.fromJson(Map<String, dynamic> json) =>
      PrayerNotificationPref(
        enabled: json['enabled'] as bool? ?? true,
        minutesBefore: json['minutesBefore'] as int? ?? 0,
      );

  static const defaultPref = PrayerNotificationPref(enabled: true);
}