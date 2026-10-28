import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/quran_models.dart';

/// Last reading position. `null` means the user has never read anything.
class ReadingController extends ChangeNotifier {
  ReadingController(this._prefs) : _position = _read(_prefs);

  static const _key = 'last_position_v1';
  final SharedPreferences _prefs;
  AyahRef? _position;
  Timer? _debounce;

  static AyahRef? _read(SharedPreferences p) {
    final raw = p.getString(_key);
    return raw == null ? null : AyahRef.tryParse(raw);
  }

  AyahRef? get position => _position;

  /// Called frequently while scrolling; persistence is debounced.
  void update(AyahRef ref) {
    if (ref == _position) return;
    _position = ref;
    notifyListeners();
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 600),
      () => _prefs.setString(_key, ref.key),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
