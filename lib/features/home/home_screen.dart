import 'package:flutter/material.dart';
import 'package:quran_app/features/prayer/prayer_times_screen.dart';

import '../../app/app_scope.dart';
import '../../core/layout.dart';
import '../../core/navigation.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/motion.dart';
import '../../core/widgets/section_header.dart';
import '../prayer/widgets/next_prayer_card.dart';
import '../surahs/widgets/surah_tile.dart';
import 'widgets/continue_reading_card.dart';
import 'widgets/daily_verse_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// Quick-access picks shown on Home.
  static const _previewSurahs = [1, 18, 36, 55, 67];

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final text = Theme.of(context).textTheme;
    final pad = AppLayout.pagePadding(context);

    Duration stagger(int i) => Duration(milliseconds: 70 * i);

    return ContentWidth(
      child: ListView(
        key: const PageStorageKey('home'),
        padding: EdgeInsets.fromLTRB(pad, AppSpacing.xl, pad, AppSpacing.xxl),
        children: [
          FadeSlideIn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('As-salamu alaykum', style: text.headlineMedium),
                const SizedBox(height: AppSpacing.xs),
                Text('Take a quiet moment with the Quran.',
                    style: text.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          FadeSlideIn(
            delay: stagger(1),
            child: const ContinueReadingCard(),
          ),
          const SizedBox(height: AppSpacing.xl),
          FadeSlideIn(
            delay: stagger(2),
            child: const DailyVerseCard(),
          ),
          const SizedBox(height: AppSpacing.xl),
          FadeSlideIn(
            delay: stagger(3),
            child: NextPrayerCard(
              controller: app.prayer,
              settings: app.settings,
              compact: true,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PrayerTimesScreen()),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          FadeSlideIn(
            delay: stagger(4),
            child: SectionHeader(
              title: 'Surahs',
              actionLabel: 'View All Surahs',
              onAction: () => app.tab.value = 1,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (var i = 0; i < _previewSurahs.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: FadeSlideIn(
                delay: stagger(5 + i),
                child: SurahTile(
                  surah: app.repository.surah(_previewSurahs[i]),
                  onTap: () =>
                      openReader(context, surah: _previewSurahs[i]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}