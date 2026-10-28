import 'package:flutter/material.dart';
import 'package:quran_app/data/models/prayer_model.dart';
import 'package:quran_app/state/prayer_controller.dart';
import 'package:quran_app/state/prayer_setting_controller.dart';

import '../../../app/app_scope.dart';
import '../../../core/layout.dart';
import '../../../core/responsive.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/motion.dart';

class PrayerSettingsScreen extends StatelessWidget {
  const PrayerSettingsScreen({super.key});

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
        title: Text('Prayer Settings', style: Theme.of(context).textTheme.titleMedium),
      ),
      body: MediaQuery(
        // Cap accessibility text scaling so large system font sizes can't
        // reintroduce overflow in the fixed-height rows/sheets below.
        data: MediaQuery.of(context).copyWith(
          textScaler: Responsive.clampedTextScaler(context),
        ),
        child: ContentWidth(
          child: ListenableBuilder(
            listenable: Listenable.merge([app.prayer, app.prayerSettings, app.settings]),
            builder: (context, _) {
              return ListView(
                padding: EdgeInsets.fromLTRB(pad, AppSpacing.lg, pad, AppSpacing.xxl),
                children: [
                  FadeSlideIn(child: _LocationGroup(app: app)),
                  const SizedBox(height: AppSpacing.xl),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 60),
                    child: _CalculationGroup(app: app),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 120),
                    child: _NotificationsGroup(app: app),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 180),
                    child: _TimeFormatGroup(app: app),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared small pieces (kept local to this screen; mirrors the existing
// Settings screen's card/group look without touching that file).
// ---------------------------------------------------------------------------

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
          padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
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
    final size = 36 * Responsive.scale(context, min: 0.9, max: 1.15);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.sm - 4),
      ),
      child: Icon(icon, size: 20 * Responsive.scale(context, min: 0.9, max: 1.15), color: AppColors.primary),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          children: [
            _RowIcon(icon),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleMedium?.copyWith(fontSize: 15)),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: text.bodyMedium?.copyWith(fontSize: 12.5),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (trailing != null)
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.sm),
                  child: Text(
                    trailing!,
                    style: text.bodyMedium,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ),
              ),
            if (onTap != null)
              const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

/// Cap for any modal bottom sheet on this screen: bounded height (scrolls
/// instead of overflowing) and, on tablet/desktop, a bounded width so it
/// doesn't stretch edge to edge. Pass this straight to
/// `showModalBottomSheet`'s own `constraints` — do NOT wrap the sheet's
/// child in `Center`/`Align` to apply it, since those widgets expand to
/// fill whatever height the (scroll-controlled) route offers, which is what
/// made the sheet look full-screen.
BoxConstraints _sheetConstraints(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  final maxWidth = Responsive.maxContentWidth(context);
  return BoxConstraints(
    maxHeight: size.height * 0.85,
    maxWidth: maxWidth.isFinite ? maxWidth : size.width,
  );
}

Future<T?> _showOptionSheet<T>(
  BuildContext context, {
  required String title,
  required List<(T value, String label)> options,
  required T current,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    constraints: _sheetConstraints(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    ),
    builder: (context) {
      final text = Theme.of(context).textTheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: Text(title, style: text.titleMedium),
              ),
              const SizedBox(height: AppSpacing.sm),
              // Flexible + shrink-wrapped ListView: scrolls if the option
              // list is taller than the constrained sheet height, instead
              // of overflowing.
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final (value, label) = options[index];
                    return InkWell(
                      onTap: () => Navigator.of(context).pop(value),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                          vertical: AppSpacing.md,
                        ),
                        child: Row(
                          children: [
                            Expanded(child: Text(label, style: text.bodyLarge)),
                            if (value == current)
                              const Icon(Icons.check_rounded, color: AppColors.primary),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Groups
// ---------------------------------------------------------------------------

class _LocationGroup extends StatelessWidget {
  const _LocationGroup({required this.app});
  final AppServices app;

  @override
  Widget build(BuildContext context) {
    final location = app.prayerSettings.location;
    final needsPermission = app.prayer.status == PrayerLoadStatus.needsLocation;

    return _Group(
      title: 'Location',
      children: [
        _InfoRow(
          icon: Icons.location_on_outlined,
          title: location?.displayLabel ?? 'Not set',
          subtitle: needsPermission
              ? (app.prayer.errorMessage ?? 'Location permission needed')
              : 'Used to calculate prayer times for your area',
        ),
        _InfoRow(
          icon: Icons.my_location_rounded,
          title: 'Use current location',
          onTap: app.prayer.load,
        ),
      ],
    );
  }
}

class _CalculationGroup extends StatelessWidget {
  const _CalculationGroup({required this.app});
  final AppServices app;

  @override
  Widget build(BuildContext context) {
    final settings = app.prayerSettings;

    return _Group(
      title: 'Calculation',
      children: [
        _InfoRow(
          icon: Icons.calculate_outlined,
          title: 'Calculation method',
          subtitle: settings.method.label,
          onTap: () async {
            final choice = await _showOptionSheet<PrayerCalculationMethod>(
              context,
              title: 'Calculation Method',
              current: settings.method,
              options: [
                for (final m in PrayerCalculationMethod.values) (m, m.label),
              ],
            );
            if (choice != null) settings.setMethod(choice);
          },
        ),
        _InfoRow(
          icon: Icons.architecture_rounded,
          title: 'Asr calculation',
          subtitle: settings.asrMethod.label,
          onTap: () async {
            final choice = await _showOptionSheet<AsrMethod>(
              context,
              title: 'Asr Calculation',
              current: settings.asrMethod,
              options: [for (final m in AsrMethod.values) (m, m.label)],
            );
            if (choice != null) settings.setAsrMethod(choice);
          },
        ),
      ],
    );
  }
}

class _NotificationsGroup extends StatelessWidget {
  const _NotificationsGroup({required this.app});
  final AppServices app;

  @override
  Widget build(BuildContext context) {
    final settings = app.prayerSettings;

    return _Group(
      title: 'Notifications',
      children: [
        for (final name in PrayerName.values)
          Builder(
            builder: (context) {
              final pref = settings.notificationPrefs[name] ??
                  PrayerNotificationPref.defaultPref;
              return _InfoRow(
                icon: name.icon,
                title: name.label,
                subtitle: pref.enabled
                    ? (pref.minutesBefore > 0
                        ? 'On · ${pref.minutesBefore} min before'
                        : 'On · at prayer time')
                    : 'Off',
                onTap: () => _openReminderSheet(context, name, pref, settings),
              );
            },
          ),
      ],
    );
  }

  Future<void> _openReminderSheet(
    BuildContext context,
    PrayerName name,
    PrayerNotificationPref pref,
    PrayerSettingsController settings,
  ) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      constraints: _sheetConstraints(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (context) => _ReminderSheet(name: name, pref: pref, settings: settings),
    );
  }
}

class _ReminderSheet extends StatefulWidget {
  const _ReminderSheet({required this.name, required this.pref, required this.settings});

  final PrayerName name;
  final PrayerNotificationPref pref;
  final PrayerSettingsController settings;

  @override
  State<_ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<_ReminderSheet> {
  static const _options = [0, 5, 10, 15, 20, 30];
  late bool _enabled = widget.pref.enabled;
  late int _minutesBefore = widget.pref.minutesBefore;

  void _save() {
    widget.settings.setNotificationPref(
      widget.name,
      PrayerNotificationPref(enabled: _enabled, minutesBefore: _minutesBefore),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.name.label, style: text.headlineMedium),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text('Reminder enabled', style: text.titleMedium?.copyWith(fontSize: 15)),
                ),
                Switch(
                  value: _enabled,
                  onChanged: (v) {
                    setState(() => _enabled = v);
                    _save();
                  },
                ),
              ],
            ),
            if (_enabled) ...[
              const SizedBox(height: AppSpacing.lg),
              Text('Reminder', style: text.bodyMedium),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final minutes in _options)
                    _MinutesChip(
                      label: minutes == 0 ? 'At prayer time' : '$minutes min before',
                      selected: _minutesBefore == minutes,
                      onTap: () {
                        setState(() => _minutesBefore = minutes);
                        _save();
                      },
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MinutesChip extends StatelessWidget {
  const _MinutesChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          style: text.labelLarge?.copyWith(
            fontSize: 13,
            color: selected ? AppColors.onPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _TimeFormatGroup extends StatelessWidget {
  const _TimeFormatGroup({required this.app});
  final AppServices app;

  @override
  Widget build(BuildContext context) {
    final settings = app.settings;
    return _Group(
      title: 'Time Format',
      children: [
        _InfoRow(
          icon: Icons.access_time_rounded,
          title: settings.use24HourFormat ? '24-hour' : '12-hour',
          subtitle: 'Applies across the app',
          trailing: 'Change',
          onTap: () => settings.setUse24HourFormat(!settings.use24HourFormat),
        ),
      ],
    );
  }
}