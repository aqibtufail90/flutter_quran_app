import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../data/models/quran_models.dart';
import '../theme/app_theme.dart';

/// Toggles a bookmark for [ayah] with a soft scale/fade icon swap.
class BookmarkButton extends StatelessWidget {
  const BookmarkButton({super.key, required this.ayah});

  final AyahRef ayah;

  @override
  Widget build(BuildContext context) {
    final bookmarks = context.app.bookmarks;
    return ListenableBuilder(
      listenable: bookmarks,
      builder: (context, _) {
        final saved = bookmarks.contains(ayah);
        return IconButton(
          tooltip: saved ? 'Remove bookmark' : 'Bookmark this ayah',
          visualDensity: VisualDensity.compact,
          onPressed: () => bookmarks.toggle(ayah),
          icon: AnimatedSwitcher(
            duration: AppDurations.fast,
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.7, end: 1).animate(animation),
                child: child,
              ),
            ),
            child: Icon(
              saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              key: ValueKey(saved),
              color: saved ? AppColors.gold : AppColors.textTertiary,
            ),
          ),
        );
      },
    );
  }
}
