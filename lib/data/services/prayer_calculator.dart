import 'package:adhan/adhan.dart' as adhan;
import 'package:quran_app/data/models/prayer_model.dart';


/// The only door the app uses to reach prayer-time math. To calculate
/// offline with a different library, or call a remote API, implement this
/// interface and swap it in main.dart — nothing else changes.
abstract class PrayerTimeCalculator {
  DailyPrayerTimes calculate({
    required PrayerLocation location,
    required DateTime date,
    required PrayerCalculationMethod method,
    required AsrMethod asrMethod,
  });
}

/// Wraps the `adhan` package (a Dart port of the widely-used Batoulapps
/// Adhan library). Kept as a thin adapter so a change of astronomy library
/// only touches this file.
class AdhanPrayerTimeCalculator implements PrayerTimeCalculator {
  @override
  DailyPrayerTimes calculate({
    required PrayerLocation location,
    required DateTime date,
    required PrayerCalculationMethod method,
    required AsrMethod asrMethod,
  }) {
    final coordinates = adhan.Coordinates(location.latitude, location.longitude);
    final params = _paramsFor(method)
      ..madhab =
          asrMethod == AsrMethod.hanafi ? adhan.Madhab.hanafi : adhan.Madhab.shafi;

    final times = adhan.PrayerTimes(
      coordinates,
      adhan.DateComponents.from(date),
      params,
    );

    return DailyPrayerTimes(
      date: DateTime(date.year, date.month, date.day),
      fajr: times.fajr,
      sunrise: times.sunrise,
      dhuhr: times.dhuhr,
      asr: times.asr,
      maghrib: times.maghrib,
      isha: times.isha,
    );
  }

  adhan.CalculationParameters _paramsFor(PrayerCalculationMethod method) {
    final adhanMethod = switch (method) {
      PrayerCalculationMethod.muslimWorldLeague =>
        adhan.CalculationMethod.muslim_world_league,
      PrayerCalculationMethod.egyptian => adhan.CalculationMethod.egyptian,
      PrayerCalculationMethod.karachi => adhan.CalculationMethod.karachi,
      PrayerCalculationMethod.ummAlQura => adhan.CalculationMethod.umm_al_qura,
      PrayerCalculationMethod.dubai => adhan.CalculationMethod.dubai,
      PrayerCalculationMethod.qatar => adhan.CalculationMethod.qatar,
      PrayerCalculationMethod.kuwait => adhan.CalculationMethod.kuwait,
      PrayerCalculationMethod.moonsightingCommittee =>
        adhan.CalculationMethod.moon_sighting_committee,
      PrayerCalculationMethod.singapore => adhan.CalculationMethod.singapore,
      PrayerCalculationMethod.northAmerica =>
        adhan.CalculationMethod.north_america,
      // The package doesn't ship a Diyanet/Turkey preset; Turkey's angles
      // (Fajr 18°, Isha 17°) are close to MWL, used here as the base.
      PrayerCalculationMethod.turkey => adhan.CalculationMethod.muslim_world_league,
      PrayerCalculationMethod.other => adhan.CalculationMethod.other,
    };
    return adhanMethod.getParameters();
  }
}