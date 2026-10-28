import 'package:geolocator/geolocator.dart';
import 'package:quran_app/data/models/prayer_model.dart';


/// Device location services (GPS/network) are turned off system-wide.
class LocationServiceDisabledException implements Exception {}

/// The user denied the permission prompt.
class LocationPermissionDeniedException implements Exception {}

/// The user denied it permanently ("Don't ask again"); only the system
/// settings screen can change it now.
class LocationPermissionDeniedForeverException implements Exception {}

/// The app's manifest/Info.plist is missing the location permission entries
/// geolocator needs. This is a setup problem, not something the user can fix
/// by tapping a button — it throws *before* the OS permission dialog would
/// ever appear, which is why "Enable Location" silently does nothing useful
/// until this is fixed.
class LocationNotConfiguredException implements Exception {
  const LocationNotConfiguredException(this.detail);
  final String detail;
}

/// The only door the app uses to reach the device's location. To support
/// manual city search instead of/alongside GPS, add a method here rather
/// than calling `Geolocator` from the UI.
abstract class LocationProvider {
  Future<PrayerLocation> currentLocation();
}

class DeviceLocationProvider implements LocationProvider {
  @override
  Future<PrayerLocation> currentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationServiceDisabledException();
    }

    LocationPermission permission;
    try {
      permission = await Geolocator.checkPermission();
    } on PermissionDefinitionsNotFoundException catch (e) {
      throw LocationNotConfiguredException(e.toString());
    }

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw LocationPermissionDeniedException();
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw LocationPermissionDeniedForeverException();
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
    );
    return PrayerLocation(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
}