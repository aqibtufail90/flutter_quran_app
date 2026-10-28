import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:quran_app/data/models/prayer_model.dart';
import 'package:shared_preferences/shared_preferences.dart';


/// Everything about *how* prayer times are calculated and *whether/how* the
/// user is reminded. Read by [PrayerController] (which does the calculating)
/// and edited from the Prayer Settings screen. Separate from
/// [PrayerController] because settings persist and change rarely, while the
/// controller recomputes and ticks constantly — mixing them would mean every
/// settings read fights the countdown for the same notifier.
class PrayerSettingsController extends ChangeNotifier {
  PrayerSettingsController(this._prefs)
      : _location = _readLocation(_prefs),
        _method = PrayerCalculationMethod.values.firstWhere(
          (m) => m.name == _prefs.getString(_kMethod),
          orElse: () => PrayerCalculationMethod.muslimWorldLeague,
        ),
        _asrMethod = _prefs.getString(_kAsr) == AsrMethod.hanafi.name
            ? AsrMethod.hanafi
            : AsrMethod.standard,
        _notificationPrefs = _readPrefs(_prefs);

  static const _kLat = 'prayer_lat';
  static const _kLng = 'prayer_lng';
  static const _kLabel = 'prayer_location_label';
  static const _kMethod = 'prayer_method';
  static const _kAsr = 'prayer_asr_method';
  static const _kPrefs = 'prayer_notification_prefs';

  final SharedPreferences _prefs;

  PrayerLocation? _location;
  PrayerCalculationMethod _method;
  AsrMethod _asrMethod;
  Map<PrayerName, PrayerNotificationPref> _notificationPrefs;

  /// Null until the user has granted location once (or set one manually).
  PrayerLocation? get location => _location;
  PrayerCalculationMethod get method => _method;
  AsrMethod get asrMethod => _asrMethod;
  Map<PrayerName, PrayerNotificationPref> get notificationPrefs =>
      Map.unmodifiable(_notificationPrefs);

  static PrayerLocation? _readLocation(SharedPreferences p) {
    final lat = p.getDouble(_kLat);
    final lng = p.getDouble(_kLng);
    if (lat == null || lng == null) return null;
    return PrayerLocation(latitude: lat, longitude: lng, label: p.getString(_kLabel));
  }

  static Map<PrayerName, PrayerNotificationPref> _readPrefs(
    SharedPreferences p,
  ) {
    final raw = p.getString(_kPrefs);
    final result = {
      for (final name in PrayerName.values) name: PrayerNotificationPref.defaultPref,
    };
    if (raw == null) return result;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      for (final name in PrayerName.values) {
        final entry = decoded[name.name] as Map<String, dynamic>?;
        if (entry != null) result[name] = PrayerNotificationPref.fromJson(entry);
      }
    } catch (_) {
      // Corrupt/old-format data: fall back to defaults rather than crash.
    }
    return result;
  }

  Future<void> setLocation(PrayerLocation location) async {
    _location = location;
    notifyListeners();
    await _prefs.setDouble(_kLat, location.latitude);
    await _prefs.setDouble(_kLng, location.longitude);
    if (location.label != null) {
      await _prefs.setString(_kLabel, location.label!);
    } else {
      await _prefs.remove(_kLabel);
    }
  }

  Future<void> setMethod(PrayerCalculationMethod method) async {
    _method = method;
    notifyListeners();
    await _prefs.setString(_kMethod, method.name);
  }

  Future<void> setAsrMethod(AsrMethod method) async {
    _asrMethod = method;
    notifyListeners();
    await _prefs.setString(_kAsr, method.name);
  }

  Future<void> setNotificationPref(
    PrayerName name,
    PrayerNotificationPref pref,
  ) async {
    _notificationPrefs = {..._notificationPrefs, name: pref};
    notifyListeners();
    await _savePrefs();
  }

  Future<void> _savePrefs() async {
    final encoded = jsonEncode({
      for (final entry in _notificationPrefs.entries) entry.key.name: entry.value.toJson(),
    });
    await _prefs.setString(_kPrefs, encoded);
  }
}