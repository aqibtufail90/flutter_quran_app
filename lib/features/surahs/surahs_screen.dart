import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/layout.dart';
import '../../core/navigation.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/motion.dart';
import 'widgets/surah_tile.dart';

class SurahsScreen extends StatelessWidget {
  const SurahsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final surahs = context.app.repository.surahs;
    final text = Theme.of(context).textTheme;
    final pad = AppLayout.pagePadding(context);

    return ContentWidth(
      child: CustomScrollView(
        key: const PageStorageKey('surahs'),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(pad, AppSpacing.xl, pad, AppSpacing.lg),
            sliver: SliverToBoxAdapter(
              child: FadeSlideIn(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Surahs', style: text.headlineMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text('All ${surahs.length} chapters of the Quran',
                        style: text.bodyMedium),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.xxl),
            sliver: SliverList.separated(
              itemCount: surahs.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, i) {
                final tile = SurahTile(
                  surah: surahs[i],
                  onTap: () => openReader(context, surah: surahs[i].number),
                );
                // Only the first screenful animates in; the rest stay static so
                // scrolling back never replays motion.
                return i < 10
                    ? FadeSlideIn(
                        delay: Duration(milliseconds: 30 * i),
                        child: tile,
                      )
                    : tile;
              },
            ),
          ),
        ],
      ),
    );
  }
}
