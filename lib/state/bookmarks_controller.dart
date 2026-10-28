import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/quran_models.dart';

/// Bookmarks and favorites are the same concept here: one saved list,
/// newest first.
class BookmarksController extends ChangeNotifier {
  BookmarksController(this._prefs) : _refs = _read(_prefs);

  static const _key = 'bookmarks_v1';
  final SharedPreferences _prefs;
  final List<AyahRef> _refs;

  static List<AyahRef> _read(SharedPreferences p) =>
      (p.getStringList(_key) ?? [])
          .map(AyahRef.tryParse)
          .whereType<AyahRef>()
          .toList();

  List<AyahRef> get all => List.unmodifiable(_refs);
  int get count => _refs.length;
  bool contains(AyahRef ref) => _refs.contains(ref);

  Future<void> toggle(AyahRef ref) => contains(ref) ? remove(ref) : _add(ref);

  Future<void> _add(AyahRef ref) async {
    _refs.insert(0, ref);
    notifyListeners();
    await _save();
  }

  Future<void> remove(AyahRef ref) async {
    if (!_refs.remove(ref)) return;
    notifyListeners();
    await _save();
  }

  Future<void> _save() =>
      _prefs.setStringList(_key, _refs.map((r) => r.key).toList());
}
