import 'package:flutter/material.dart';
import 'package:quran_app/state/prayer_controller.dart';
import 'package:quran_app/state/prayer_setting_controller.dart';

import '../data/quran_repository.dart';

import '../state/bookmarks_controller.dart';
import '../state/reading_controller.dart';
import '../state/settings_controller.dart';

/// Everything the UI needs, built once in main() and handed down the tree.
/// Deliberately dependency-free (ChangeNotifier + InheritedWidget) so it can be
/// migrated to Riverpod/Bloc later without touching widget layout code.
class AppServices {
  AppServices({
    required this.repository,
    required this.reading,
    required this.bookmarks,
    required this.settings,
    required this.prayer,
    required this.prayerSettings,
  });

  final QuranRepository repository;
  final ReadingController reading;
  final BookmarksController bookmarks;
  final SettingsController settings;
  final PrayerController prayer;
  final PrayerSettingsController prayerSettings;

  /// Selected bottom-navigation tab (0 Home, 1 Surahs, 2 Bookmarks, 3 Settings).
  final ValueNotifier<int> tab = ValueNotifier<int>(0);
}

class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found above this context');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      services != oldWidget.services;
}

extension AppContext on BuildContext {
  AppServices get app => AppScope.of(this);
}