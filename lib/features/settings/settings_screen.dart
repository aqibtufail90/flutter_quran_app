import 'package:flutter/material.dart';
import 'package:quran_app/features/prayer/prayers_setting_screen.dart';

import '../../app/app_scope.dart';
import '../../core/layout.dart';
import '../../core/quran_text.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/motion.dart';
import '../../data/quran_constants.dart';
import '../../state/settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.app.settings;
    final text = Theme.of(context).textTheme;
    final pad = AppLayout.pagePadding(context);

    final switchTheme = SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? AppColors.onPrimary
              : AppColors.textTertiary),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.surfaceMuted),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? Colors.transparent
              : AppColors.border),
    );

    return ContentWidth(
      child: Theme(
        data: Theme.of(context).copyWith(switchTheme: switchTheme),
        child: ListenableBuilder(
          listenable: settings,
          builder: (context, _) {
            return ListView(
              key: const PageStorageKey('settings'),
              padding:
                  EdgeInsets.fromLTRB(pad, AppSpacing.xl, pad, AppSpacing.xxl),
              children: [
                FadeSlideIn(
                  child: Text('Settings', style: text.headlineMedium),
                ),
                const SizedBox(height: AppSpacing.xl),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 60),
                  child: _Group(
                    title: 'Reading',
                    children: [
                      _TextSizeRow(settings: settings),
                      _SwitchRow(
                        icon: Icons.translate_rounded,
                        title: 'Show translation',
                        subtitle: 'Display the translation under each ayah',
                        value: settings.showTranslation,
                        onChanged: settings.setShowTranslation,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 120),
                  child: _Group(
                    title: 'Appearance',
                    children: [
                      _SwitchRow(
                        icon: Icons.tag_rounded,
                        title: 'Ayah references',
                        subtitle: 'Show the surah:ayah label above each ayah',
                        value: settings.showAyahBadges,
                        onChanged: settings.setShowAyahBadges,
                      ),
                      const _InfoRow(
                        icon: Icons.light_mode_outlined,
                        title: 'Theme',
                        trailing: 'Light',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 180),
                  child: _Group(
                    title: 'Prayer',
                    children: [
                      _InfoRow(
                        icon: Icons.mosque_outlined,
                        title: 'Prayer settings',
                        showChevron: true,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PrayerSettingsScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 240),
                  child: _Group(
                    title: 'App',
                    children: [
                      _InfoRow(
                        icon: Icons.info_outline_rounded,
                        title: 'About',
                        showChevron: true,
                        onTap: () => showAboutDialog(
                          context: context,
                          applicationName: 'Quran',
                          applicationVersion: '1.0.0',
                          children: const [
                            SizedBox(height: AppSpacing.md),
                            Text(
                              'A calm, distraction-free place to read and reflect on the Quran.',
                            ),
                          ],
                        ),
                      ),
                      const _InfoRow(
                        icon: Icons.phone_iphone_rounded,
                        title: 'Version',
                        trailing: '1.0.0',
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            bottom: AppSpacing.sm,
          ),
          child: Text(
            title.toUpperCase(),
            style: text.labelLarge?.copyWith(
              fontSize: 12,
              letterSpacing: 1.2,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(indent: AppSpacing.lg),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _RowIcon extends StatelessWidget {
  const _RowIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.sm - 4),
      ),
      child: Icon(icon, size: 20, color: AppColors.primary),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            _RowIcon(icon),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium?.copyWith(fontSize: 15)),
                  Text(subtitle,
                      style: text.bodyMedium?.copyWith(fontSize: 12.5)),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    this.trailing,
    this.showChevron = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? trailing;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md + 2,
        ),
        child: Row(
          children: [
            _RowIcon(icon),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(title, style: text.titleMedium?.copyWith(fontSize: 15)),
            ),
            if (trailing != null)
              Text(trailing!, style: text.bodyMedium),
            if (showChevron)
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _TextSizeRow extends StatelessWidget {
  const _TextSizeRow({required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const _RowIcon(Icons.format_size_rounded),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text('Arabic text size',
                    style: text.titleMedium?.copyWith(fontSize: 15)),
              ),
              Text('${settings.arabicSize.round()}', style: text.bodyMedium),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.surfaceMuted,
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.10),
              showValueIndicator: ShowValueIndicator.never,
            ),
            child: Slider(
              min: SettingsController.minArabicSize,
              max: SettingsController.maxArabicSize,
              divisions: 11,
              value: settings.arabicSize,
              onChanged: settings.setArabicSize,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Text(
              bismillah,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: QuranText.arabic(settings.arabicSize, height: 1.8),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}