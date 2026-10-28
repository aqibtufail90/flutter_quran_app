/// Formats [time] as a clock string, honoring the app-wide 12/24-hour
/// preference (`SettingsController.use24HourFormat`) so Prayer Times reads
/// consistently with the rest of the app.
String formatPrayerTime(DateTime time, {required bool use24Hour}) {
  if (use24Hour) {
    return '${_two(time.hour)}:${_two(time.minute)}';
  }
  final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final suffix = time.hour < 12 ? 'AM' : 'PM';
  return '$hour12:${_two(time.minute)} $suffix';
}

/// "01:24:35" — used by the full countdown on the Prayer Times screen.
String formatCountdownClock(Duration d) {
  final clamped = d.isNegative ? Duration.zero : d;
  final h = clamped.inHours;
  final m = clamped.inMinutes.remainder(60);
  final s = clamped.inSeconds.remainder(60);
  return '${_two(h)}:${_two(m)}:${_two(s)}';
}

/// "1h 24m" — used by the compact Home card.
String formatCountdownShort(Duration d) {
  final clamped = d.isNegative ? Duration.zero : d;
  final h = clamped.inHours;
  final m = clamped.inMinutes.remainder(60);
  if (h == 0) return '${m}m';
  return '${h}h ${m}m';
}

String _two(int n) => n.toString().padLeft(2, '0');