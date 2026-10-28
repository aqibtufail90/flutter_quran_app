import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:quran_app/data/models/prayer_model.dart';
import 'package:quran_app/data/services/location_service.dart';
import 'package:quran_app/data/services/notification_scheduler.dart';
import 'package:quran_app/data/services/prayer_calculator.dart';
import 'package:quran_app/state/prayer_setting_controller.dart';


enum PrayerLoadStatus { loading, ready, needsLocation, error }

/// Computes and live-updates prayer times.
///
/// Split into two notification channels on purpose:
/// - [countdown] (a `ValueNotifier`) ticks every second — only the small
///   countdown text should listen to it.
/// - the controller itself (a `ChangeNotifier`) only calls `notifyListeners`
///   when something a whole screen cares about actually changes: today's
///   times loaded, the next prayer advanced, or an error occurred. This is
///   what keeps a 1-second timer from rebuilding the entire Prayer screen.
class PrayerController extends ChangeNotifier {
  PrayerController({
    required PrayerTimeCalculator calculator,
    required LocationProvider locationProvider,
    required PrayerSettingsController settings,
    PrayerNotificationScheduler? notificationScheduler,
  })  : _calculator = calculator,
        _locationProvider = locationProvider,
        _settings = settings,
        _notificationScheduler = notificationScheduler {
    _settings.addListener(_onSettingsChanged);
  }

  final PrayerTimeCalculator _calculator;
  final LocationProvider _locationProvider;
  final PrayerSettingsController _settings;
  final PrayerNotificationScheduler? _notificationScheduler;

  final ValueNotifier<Duration> countdown = ValueNotifier(Duration.zero);

  PrayerLoadStatus _status = PrayerLoadStatus.loading;
  String? _errorMessage;
  DailyPrayerTimes? _today;
  DailyPrayerTimes? _tomorrow;
  PrayerName? _nextPrayer;
  DateTime? _nextPrayerTime;
  Timer? _ticker;

  PrayerLoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  DailyPrayerTimes? get today => _today;
  PrayerName? get nextPrayer => _nextPrayer;
  DateTime? get nextPrayerTime => _nextPrayerTime;

  /// True once every prayer today has passed and we're counting down to
  /// tomorrow's Fajr instead.
  bool get isCountingToTomorrow =>
      _nextPrayerTime != null && _today != null && _nextPrayerTime!.day != _today!.date.day;

  Future<void> load() async {
    _status = PrayerLoadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final location = _settings.location ?? await _resolveAndPersistLocation();
      _recompute(location);
      _status = PrayerLoadStatus.ready;
      _startTicker();
      await _rescheduleNotifications();
    } on LocationPermissionDeniedException {
      _status = PrayerLoadStatus.needsLocation;
      _errorMessage = 'Location access was denied.';
    } on LocationPermissionDeniedForeverException {
      _status = PrayerLoadStatus.needsLocation;
      _errorMessage =
          'Location access is permanently denied. Enable it from system settings.';
    } on LocationServiceDisabledException {
      _status = PrayerLoadStatus.needsLocation;
      _errorMessage = 'Location services are turned off on this device.';
    } on LocationNotConfiguredException catch (e) {
      // Not something a retry fixes — the app's manifest/Info.plist is
      // missing the location permission entries geolocator needs. See
      // pubspec_additions_prayer.yaml for the exact lines to add.
      _status = PrayerLoadStatus.error;
      _errorMessage = 'Location isn\'t set up correctly in this build yet. '
          'Add the location permissions to AndroidManifest.xml / Info.plist '
          '(see pubspec_additions_prayer.yaml), then rebuild the app — '
          'reloading in the running app won\'t pick this up.'
          '${kDebugMode ? '\n\n${e.detail}' : ''}';
    } catch (e) {
      _status = PrayerLoadStatus.error;
      _errorMessage = kDebugMode
          ? 'Could not calculate prayer times: $e'
          : 'Could not calculate prayer times. Please try again.';
    }
    notifyListeners();
  }

  Future<PrayerLocation> _resolveAndPersistLocation() async {
    final location = await _locationProvider.currentLocation();
    await _settings.setLocation(location);
    return location;
  }

  /// Called by Settings when location/method/madhab change, so the newly
  /// selected configuration takes effect without a manual reload.
  void _onSettingsChanged() {
    if (_settings.location == null) return;
    _recompute(_settings.location!);
    notifyListeners();
    _rescheduleNotifications();
  }

  void _recompute(PrayerLocation location) {
    final now = DateTime.now();
    _today = _calculator.calculate(
      location: location,
      date: now,
      method: _settings.method,
      asrMethod: _settings.asrMethod,
    );
    _tomorrow = _calculator.calculate(
      location: location,
      date: now.add(const Duration(days: 1)),
      method: _settings.method,
      asrMethod: _settings.asrMethod,
    );
    _advance(now);
  }

  /// Finds the next upcoming prayer relative to [now], rolling into
  /// tomorrow's Fajr once Isha has passed.
  void _advance(DateTime now) {
    for (final slot in _today!.slots) {
      if (slot.time.isAfter(now)) {
        _nextPrayer = slot.name;
        _nextPrayerTime = slot.time;
        return;
      }
    }
    _nextPrayer = PrayerName.fajr;
    _nextPrayerTime = _tomorrow!.fajr;
  }

  void _startTicker() {
    _ticker?.cancel();
    _tick();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final now = DateTime.now();

    // Midnight rollover: today's data is for yesterday now — shift the
    // window forward a day and recompute.
    if (_today != null && now.day != _today!.date.day) {
      final location = _settings.location;
      if (location != null) _recompute(location);
      notifyListeners();
      _rescheduleNotifications();
      return;
    }

    if (_nextPrayerTime == null) return;
    final remaining = _nextPrayerTime!.difference(now);

    if (remaining.isNegative) {
      // The prayer we were counting down to has arrived — advance and let
      // listeners know the *screen-relevant* state changed.
      _advance(now);
      notifyListeners();
      return;
    }
    countdown.value = remaining;
  }

  Future<void> _rescheduleNotifications() async {
    final scheduler = _notificationScheduler;
    if (scheduler == null || _today == null || _tomorrow == null) return;
    await scheduler.scheduleAll(
      today: _today!,
      tomorrow: _tomorrow!,
      prefs: _settings.notificationPrefs,
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    countdown.dispose();
    _settings.removeListener(_onSettingsChanged);
    super.dispose();
  }
}