import 'package:flutter/material.dart';
import 'package:quran_app/data/models/prayer_model.dart';
import 'package:quran_app/features/prayer/prayers_setting_screen.dart';
import 'package:quran_app/features/prayer/widgets/next_prayer_card.dart';
import 'package:quran_app/features/prayer/widgets/prayer_row_tile.dart';
import 'package:quran_app/state/prayer_controller.dart';

import '../../../app/app_scope.dart';
import '../../../core/layout.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/motion.dart';
import '../../../core/widgets/section_header.dart';


class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final pad = AppLayout.pagePadding(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text('Prayer Times', style: Theme.of(context).textTheme.titleMedium),
        actions: [
          IconButton(
            tooltip: 'Prayer Settings',
            icon: const Icon(Icons.tune_rounded, color: AppColors.textSecondary),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PrayerSettingsScreen()),
            ),
          ),
        ],
      ),
      body: ContentWidth(
        child: ListenableBuilder(
          listenable: app.prayer,
          builder: (context, _) {
            return switch (app.prayer.status) {
              PrayerLoadStatus.loading => const _Loading(),
              PrayerLoadStatus.needsLocation => _NeedsLocation(onEnable: app.prayer.load),
              PrayerLoadStatus.error => _ErrorState(
                  message: app.prayer.errorMessage,
                  onRetry: app.prayer.load,
                ),
              PrayerLoadStatus.ready => _Ready(pad: pad),
            };
          },
        ),
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: AppSpacing.lg),
          Text('Calculating prayer times…', style: text.bodyMedium),
        ],
      ),
    );
  }
}

class _NeedsLocation extends StatelessWidget {
  const _NeedsLocation({required this.onEnable});

  final Future<void> Function() onEnable;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.location_on_outlined,
      title: 'Location Needed',
      message:
          'Location is needed to calculate accurate prayer times for your area.',
      actionLabel: 'Enable Location',
      onAction: onEnable,
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String? message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.error_outline_rounded,
      title: 'Something Went Wrong',
      message: message ?? 'Could not load prayer times.',
      actionLabel: 'Retry',
      onAction: onRetry,
    );
  }
}

class _Ready extends StatelessWidget {
  const _Ready({required this.pad});

  final double pad;

  PrayerRowState _stateFor(PrayerController controller, PrayerSlot slot) {
    if (!controller.isCountingToTomorrow && controller.nextPrayer == slot.name) {
      return PrayerRowState.next;
    }
    return slot.time.isBefore(DateTime.now())
        ? PrayerRowState.completed
        : PrayerRowState.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final controller = app.prayer;
    final today = controller.today!;

    return ListView(
      padding: EdgeInsets.fromLTRB(pad, AppSpacing.lg, pad, AppSpacing.xxl),
      children: [
        FadeSlideIn(
          child: NextPrayerCard(controller: controller, settings: app.settings),
        ),
        const SizedBox(height: AppSpacing.xxl),
        const FadeSlideIn(
          delay: Duration(milliseconds: 60),
          child: SectionHeader(title: "Today's Prayers"),
        ),
        const SizedBox(height: AppSpacing.sm),
        ListenableBuilder(
          listenable: app.prayerSettings,
          builder: (context, _) {
            final prefs = app.prayerSettings.notificationPrefs;
            return Column(
              children: [
                for (var i = 0; i < today.slots.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: FadeSlideIn(
                      delay: Duration(milliseconds: 60 + 40 * i),
                      child: PrayerRowTile(
                        slot: today.slots[i],
                        state: _stateFor(controller, today.slots[i]),
                        use24Hour: app.settings.use24HourFormat,
                        notificationsEnabled:
                            prefs[today.slots[i].name]?.enabled ?? true,
                        onToggleNotification: (enabled) {
                          final name = today.slots[i].name;
                          final current =
                              prefs[name] ?? PrayerNotificationPref.defaultPref;
                          app.prayerSettings.setNotificationPref(
                            name,
                            current.copyWith(enabled: enabled),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}