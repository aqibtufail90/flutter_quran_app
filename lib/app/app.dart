import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'app_scope.dart';
import 'main_shell.dart';

class QuranApp extends StatelessWidget {
  const QuranApp({
    super.key,
    required this.services,
    required this.onboardingBuilder,
  });

  final AppServices services;

  /// Builds your existing onboarding screen. Call [onComplete] when the user
  /// finishes it; the app then transitions to the main shell (and remembers it).
  final Widget Function(VoidCallback onComplete) onboardingBuilder;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      services: services,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Quran',
        theme: AppTheme.light,
        themeMode: ThemeMode.light,
        home: ListenableBuilder(
          listenable: services.settings,
          builder: (context, _) {
            return AnimatedSwitcher(
              duration: AppDurations.medium,
              child: services.settings.onboarded
                  ? const MainShell(key: ValueKey('main'))
                  : KeyedSubtree(
                      key: const ValueKey('onboarding'),
                      child: onboardingBuilder(
                        services.settings.completeOnboarding,
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }
}
