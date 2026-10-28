import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/bookmarks/bookmarks_screen.dart';
import '../features/home/home_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/surahs/surahs_screen.dart';
import 'app_scope.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const _pages = <Widget>[
    HomeScreen(),
    SurahsScreen(),
    BookmarksScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final tab = context.app.tab;

    return ValueListenableBuilder<int>(
      valueListenable: tab,
      builder: (context, index, _) {
        return PopScope(
          // Back from any secondary tab returns to Home before exiting.
          canPop: index == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) tab.value = 0;
          },
          child: Scaffold(
            body: SafeArea(
              bottom: false,
              child: AnimatedSwitcher(
                duration: AppDurations.fast,
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: KeyedSubtree(
                  key: ValueKey(index),
                  child: _pages[index],
                ),
              ),
            ),
            bottomNavigationBar: _BottomNav(
              index: index,
              onSelected: (i) => tab.value = i,
            ),
          ),
        );
      },
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.index, required this.onSelected});

  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final labelStyle =
        Theme.of(context).textTheme.labelLarge!.copyWith(fontSize: 12);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: onSelected,
        height: 68,
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        indicatorColor: AppColors.primary.withValues(alpha: 0.10),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        animationDuration: AppDurations.fast,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return labelStyle.copyWith(
            color: selected ? AppColors.primary : AppColors.textTertiary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: AppColors.textTertiary),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primary),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined, color: AppColors.textTertiary),
            selectedIcon:
                Icon(Icons.menu_book_rounded, color: AppColors.primary),
            label: 'Surahs',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded,
                color: AppColors.textTertiary),
            selectedIcon:
                Icon(Icons.bookmark_rounded, color: AppColors.primary),
            label: 'Bookmarks',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined, color: AppColors.textTertiary),
            selectedIcon:
                Icon(Icons.settings_rounded, color: AppColors.primary),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
