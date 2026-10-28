import 'models/quran_models.dart';
import 'sample_ayahs.dart';
import 'surah_index.dart';

/// The only door the UI uses to reach Quran content.
///
/// To connect real data: implement this interface (SQLite, bundled JSON,
/// remote API + cache), `await load()` once at startup, and swap the instance
/// in main.dart. Reads stay synchronous after `load()`, so no screen changes.
abstract class QuranRepository {
  Future<void> load();

  List<Surah> get surahs;
  Surah surah(int number);

  /// Whether ayah text is available for this surah.
  bool hasText(int surah);
  List<Ayah> ayahsOf(int surah);
  Ayah? ayah(AyahRef ref);

  Ayah verseOfTheDay(DateTime date);
}

class LocalQuranRepository implements QuranRepository {
  final Map<int, List<Ayah>> _ayahs = {};

  static const _dailyRefs = <AyahRef>[
    AyahRef(94, 5),
    AyahRef(1, 2),
    AyahRef(108, 1),
    AyahRef(1, 6),
    AyahRef(94, 6),
    AyahRef(112, 1),
    AyahRef(94, 8),
  ];

  @override
  Future<void> load() async {
    sampleAyahs.forEach((surah, rows) {
      _ayahs[surah] = [
        for (var i = 0; i < rows.length; i++)
          Ayah(
            ref: AyahRef(surah, i + 1),
            arabic: rows[i].$1,
            translation: rows[i].$2,
          ),
      ];
    });
  }

  @override
  List<Surah> get surahs => surahIndex;

  @override
  Surah surah(int number) => surahIndex[number - 1];

  @override
  bool hasText(int surah) => _ayahs.containsKey(surah);

  @override
  List<Ayah> ayahsOf(int surah) => _ayahs[surah] ?? const [];

  @override
  Ayah? ayah(AyahRef ref) {
    final list = _ayahs[ref.surah];
    if (list == null || ref.ayah < 1 || ref.ayah > list.length) return null;
    return list[ref.ayah - 1];
  }

  @override
  Ayah verseOfTheDay(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year)).inDays;
    return ayah(_dailyRefs[dayOfYear % _dailyRefs.length])!;
  }
}
