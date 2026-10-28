import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quran_app/app/app_scope.dart';
import 'package:quran_app/app/main_shell.dart';
import 'package:quran_app/core/theme/app_theme.dart';
import 'package:quran_app/data/quran_repository.dart';
import 'package:quran_app/data/services/location_service.dart';
import 'package:quran_app/data/services/notification_scheduler.dart';
import 'package:quran_app/data/services/prayer_calculator.dart';
import 'package:quran_app/features/login_feature/forget_password/forget_password_screen.dart';
import 'package:quran_app/features/login_feature/sign-in/sign_in_screen.dart';
import 'package:quran_app/features/login_feature/sign-up/sign_up_screen.dart';

import 'package:quran_app/state/bookmarks_controller.dart';
import 'package:quran_app/state/prayer_controller.dart';
import 'package:quran_app/state/prayer_setting_controller.dart';
import 'package:quran_app/state/reading_controller.dart';
import 'package:quran_app/state/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/onboarding/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
  );

  final prefs = await SharedPreferences.getInstance();

  // Swap LocalQuranRepository for a full-dataset implementation later.
  final repository = LocalQuranRepository();
  await repository.load();

  final prayerSettings = PrayerSettingsController(prefs);
  final prayer = PrayerController(
    calculator: AdhanPrayerTimeCalculator(),
    locationProvider: DeviceLocationProvider(),
    settings: prayerSettings,
    // Notifications need native setup (see pubspec_additions_prayer.yaml and
    // AndroidManifest/Info.plist notes) before this can schedule real alarms.
    notificationScheduler: LocalPrayerNotificationScheduler(),
  );

  runApp(
    QuranApp(
      services: AppServices(
        repository: repository,
        reading: ReadingController(prefs),
        bookmarks: BookmarksController(prefs),
        settings: SettingsController(prefs),
        prayer: prayer,
        prayerSettings: prayerSettings,
      ),
    ),
  );

  // Kicks off location resolution + calculation without blocking first paint;
  // the Prayer screen and Home card show their own loading state meanwhile.
  unawaited(prayer.load());
}

class QuranApp extends StatelessWidget {
  const QuranApp({super.key, required this.services});

  final AppServices services;

  /// Enters the main app and clears the auth stack so Back can't return to it.
  void _goHome(BuildContext context) => Navigator.of(context)
      .pushNamedAndRemoveUntil('/home', (route) => false);

  @override
  Widget build(BuildContext context) {
    return AppScope(
      services: services,
      child: MaterialApp(
        title: 'Quran',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        themeMode: ThemeMode.light,
        initialRoute: '/onboarding',
        routes: {
          '/onboarding': (context) => OnboardingScreen(
                onFinished: () =>
                    Navigator.of(context).pushReplacementNamed('/sign-in'),
              ),
          '/sign-in': (context) => SignInScreen(
                onSignedIn: (email, password) {
                  // TODO: perform real auth first; navigate only on success.
                  _goHome(context);
                },
                onGoogleSignIn: () {
                  // TODO: wire to Firebase Auth's Google provider, then _goHome.
                },
                onForgotPassword: () =>
                    Navigator.of(context).pushNamed('/forgot-password'),
                onCreateAccount: () =>
                    Navigator.of(context).pushNamed('/sign-up'),
              ),
          '/sign-up': (context) => SignUpScreen(
                onAccountCreated: (name, email, password) {
                  // TODO: create the account first; navigate only on success.
                  _goHome(context);
                },
                onGoogleSignIn: () {
                  // TODO: wire to Firebase Auth's Google provider, then _goHome.
                },
                onSignIn: () => Navigator.of(context).pop(),
                onBack: () => Navigator.of(context).pop(),
              ),
          '/forgot-password': (context) => ForgotPasswordScreen(
                onBack: () => Navigator.of(context).pop(),
                onBackToSignIn: () => Navigator.of(context)
                    .popUntil(ModalRoute.withName('/sign-in')),
              ),
          // Home / Surahs / Bookmarks / Settings live inside the shell.
          '/home': (context) => const MainShell(),
        },
      ),
    );
  }
}