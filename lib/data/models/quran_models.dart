import 'package:flutter/foundation.dart';

enum RevelationType {
  meccan('Meccan'),
  medinan('Medinan');

  const RevelationType(this.label);
  final String label;
}

@immutable
class Surah {
  const Surah(
    this.number,
    this.arabicName,
    this.name,
    this.meaning,
    this.ayahCount,
    this.type,
  );

  final int number;
  final String arabicName;
  final String name;
  final String meaning;
  final int ayahCount;
  final RevelationType type;

  /// Surah 9 has no Bismillah; Surah 1 already contains it as ayah 1.
  bool get showsBismillah => number != 1 && number != 9;

  String get ayahLabel => '$ayahCount ${ayahCount == 1 ? 'Ayah' : 'Ayahs'}';
}

/// A stable pointer to a single ayah (e.g. 2:255).
@immutable
class AyahRef {
  const AyahRef(this.surah, this.ayah);

  final int surah;
  final int ayah;

  String get key => '$surah:$ayah';

  static AyahRef? tryParse(String raw) {
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final s = int.tryParse(parts[0]);
    final a = int.tryParse(parts[1]);
    if (s == null || a == null) return null;
    return AyahRef(s, a);
  }

  @override
  bool operator ==(Object other) =>
      other is AyahRef && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(surah, ayah);
}

@immutable
class Ayah {
  const Ayah({
    required this.ref,
    required this.arabic,
    required this.translation,
  });

  final AyahRef ref;
  final String arabic;
  final String translation;

  int get surah => ref.surah;
  int get number => ref.ayah;
}
