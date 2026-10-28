import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs)
      : _arabicSize = _prefs.getDouble(_kSize) ?? defaultArabicSize,
        _showTranslation = _prefs.getBool(_kTranslation) ?? true,
        _showAyahBadges = _prefs.getBool(_kBadges) ?? true,
        _use24HourFormat = _prefs.getBool(_kTimeFormat) ?? false,
        _onboarded = _prefs.getBool(_kOnboarded) ?? false;

  static const minArabicSize = 22.0;
  static const maxArabicSize = 44.0;
  static const defaultArabicSize = 30.0;

  static const _kSize = 'arabic_size';
  static const _kTranslation = 'show_translation';
  static const _kBadges = 'show_ayah_badges';
  static const _kTimeFormat = 'use_24_hour_format';
  static const _kOnboarded = 'onboarded';

  final SharedPreferences _prefs;
  double _arabicSize;
  bool _showTranslation;
  bool _showAyahBadges;
  bool _use24HourFormat;
  bool _onboarded;

  double get arabicSize => _arabicSize;
  bool get showTranslation => _showTranslation;
  bool get showAyahBadges => _showAyahBadges;

  /// App-wide clock format. Read by the Prayer feature so prayer times match
  /// however the rest of the app is set, rather than keeping a second,
  /// disconnected preference.
  bool get use24HourFormat => _use24HourFormat;
  bool get onboarded => _onboarded;

  void setArabicSize(double v) {
    _arabicSize = v.clamp(minArabicSize, maxArabicSize).toDouble();
    notifyListeners();
    _prefs.setDouble(_kSize, _arabicSize);
  }

  void setShowTranslation(bool v) {
    _showTranslation = v;
    notifyListeners();
    _prefs.setBool(_kTranslation, v);
  }

  void setShowAyahBadges(bool v) {
    _showAyahBadges = v;
    notifyListeners();
    _prefs.setBool(_kBadges, v);
  }

  void setUse24HourFormat(bool v) {
    _use24HourFormat = v;
    notifyListeners();
    _prefs.setBool(_kTimeFormat, v);
  }

  void completeOnboarding() {
    _onboarded = true;
    notifyListeners();
    _prefs.setBool(_kOnboarded, true);
  }
}