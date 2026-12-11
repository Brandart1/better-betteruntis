import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models.dart';
import '../../core/notifications.dart';
import '../../core/providers.dart';
import '../../core/settings.dart';
import '../../core/web_language.dart';
import '../../l10n/l10n.dart';
import '../timetable/lesson_style.dart';
import 'color_picker_sheet.dart';
import 'lesson_preview.dart';
import 'notification_settings_screen.dart';
import 'subject_colors_screen.dart';
import '../common/large_text.dart';
import '../shell/drawer_items.dart' show isWebProvider;

/// Lesson states with a configurable color.
enum LessonColorKind {
  regular,
  irregular,
  cancelled,
  exam,
  supervision,
  roomBooking,
}

extension on LessonColorKind {
  String labelOf(AppLocalizations l) => switch (this) {
    LessonColorKind.regular => l.settingsKindRegular,
    LessonColorKind.irregular => l.settingsKindSubstitution,
    LessonColorKind.cancelled => l.settingsKindCancelled,
    LessonColorKind.exam => l.settingsKindExam,
    LessonColorKind.supervision => l.teacherSupervision,
    LessonColorKind.roomBooking => l.teacherRoomBooking,
  };

  /// Explanation under the label (only where the name isn't obvious).
  String? hintOf(AppLocalizations l) => switch (this) {
    LessonColorKind.supervision => l.teacherSupervisionHint,
    LessonColorKind.roomBooking => l.teacherRoomBookingHint,
    _ => null,
  };

  int? valueIn(TimetableSettings s) => switch (this) {
    LessonColorKind.regular => s.regularColor,
    LessonColorKind.irregular => s.irregularColor,
    LessonColorKind.cancelled => s.cancelledColor,
    LessonColorKind.exam => s.examColor,
    LessonColorKind.supervision => s.supervisionColor,
    LessonColorKind.roomBooking => s.roomBookingColor,
  };

  TimetableSettings apply(TimetableSettings s, int? v) => switch (this) {
    LessonColorKind.regular => s.copyWith(regularColor: v),
    LessonColorKind.irregular => s.copyWith(irregularColor: v),
    LessonColorKind.cancelled => s.copyWith(cancelledColor: v),
    LessonColorKind.exam => s.copyWith(examColor: v),
    LessonColorKind.supervision => s.copyWith(supervisionColor: v),
    LessonColorKind.roomBooking => s.copyWith(roomBookingColor: v),
  };

  /// Fill/border mode of a special state; null for regular lessons.
  StateColorMode? modeIn(TimetableSettings s) => switch (this) {
    LessonColorKind.regular => null,
    LessonColorKind.irregular => s.irregularMode,
    LessonColorKind.cancelled => s.cancelledMode,
    LessonColorKind.exam => s.examMode,
    LessonColorKind.supervision => s.supervisionMode,
    LessonColorKind.roomBooking => s.roomBookingMode,
  };

  TimetableSettings applyMode(TimetableSettings s, StateColorMode m) =>
      switch (this) {
        LessonColorKind.regular => s,
        LessonColorKind.irregular => s.copyWith(irregularMode: m),
        LessonColorKind.cancelled => s.copyWith(cancelledMode: m),
        LessonColorKind.exam => s.copyWith(examMode: m),
        LessonColorKind.supervision => s.copyWith(supervisionMode: m),
        LessonColorKind.roomBooking => s.copyWith(roomBookingMode: m),
      };

  /// Theme default color (mirrors [LessonStyle.of]): the background in fill
  /// mode, the border color in border mode.
  Color themeDefault(ColorScheme cs, [StateColorMode? mode]) {
    final border = mode == StateColorMode.border;
    return switch (this) {
      LessonColorKind.regular => cs.primaryContainer,
      LessonColorKind.irregular => border ? cs.tertiary : cs.tertiaryContainer,
      LessonColorKind.cancelled =>
        border ? cs.outline : cs.surfaceContainerHighest,
      LessonColorKind.exam => border ? cs.error : cs.errorContainer,
      LessonColorKind.supervision =>
        border ? supervisionDefaults(cs).$3 : supervisionDefaults(cs).$1,
      LessonColorKind.roomBooking =>
        border ? roomBookingDefaults(cs).$3 : roomBookingDefaults(cs).$1,
    };
  }
}

/// Route `/settings`: lesson colors and text, with a live preview on top.
class TimetableSettingsScreen extends ConsumerWidget {
  const TimetableSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(timetableSettingsProvider);
    final notifier = ref.read(timetableSettingsProvider.notifier);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final account = ref.watch(activeAccountProvider).value;
    final teacher =
        account != null &&
        !account.anonymous &&
        account.elementType == ElementType.teacher;
    final l = context.l10n;

    void resetAll() {
      final before = ref.read(timetableSettingsProvider);
      notifier.reset();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l.settingsResetDone),
            // With an action, SnackBars persist by default; time out instead.
            persist: false,
            action: SnackBarAction(
              label: l.settingsUndo,
              onPressed: () => notifier.set(before),
            ),
          ),
        );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.settingsTitle),
        actions: [
          TextButton(
            key: const ValueKey('reset-all'),
            onPressed: s == const TimetableSettings() ? null : resetAll,
            child: Text(l.settingsResetAll),
          ),
        ],
      ),
      body: Column(
        children: [
          Material(
            color: cs.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      l.settingsPreview,
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  const LessonPreview(),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                ListTile(
                  key: const ValueKey('notification-settings'),
                  leading: const Icon(Icons.notifications_outlined),
                  title: Text(l.settingsNotifications),
                  subtitle: Text(
                    account != null &&
                            ref.watch(
                              notificationPrefsProvider.select(
                                (p) => p.of(account.id).enabled,
                              ),
                            )
                        ? l.settingsNotificationsOn
                        : l.settingsNotificationsOffHint,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const NotificationSettingsScreen(),
                    ),
                  ),
                ),
                if (ref.watch(isWebProvider)) const _WebLanguageTile(),
                _Section(l.settingsSectionLessonColors),
                for (final kind in LessonColorKind.values)
                  _ColorTile(
                    kind: kind,
                    value: kind.valueIn(s),
                    defaultColor: kind.themeDefault(cs, kind.modeIn(s)),
                    onChanged: (v) =>
                        notifier.update((cur) => kind.apply(cur, v)),
                    mode: kind.modeIn(s),
                    onModeChanged: (m) =>
                        notifier.update((cur) => kind.applyMode(cur, m)),
                  ),
                ListTile(
                  key: const ValueKey('subject-colors'),
                  leading: const Icon(Icons.palette_outlined),
                  title: Text(l.settingsSubjectColors),
                  subtitle: Text(
                    s.subjectColors.isEmpty
                        ? l.settingsSubjectColorsHint
                        : l.settingsSubjectColorsCount(s.subjectColors.length),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SubjectColorsScreen(),
                    ),
                  ),
                ),
                AdaptiveSwitchTile(
                  key: const ValueKey('school-colors'),
                  title: Text(l.settingsSchoolColors),
                  subtitle: Text(l.settingsSchoolColorsHint),
                  value: s.useSchoolColors,
                  onChanged: (v) =>
                      notifier.update((c) => c.copyWith(useSchoolColors: v)),
                ),
                _Section(l.settingsSectionText),
                _SizeSlider(
                  key: const ValueKey('subject-size-slider'),
                  label: l.settingsSubjectSize,
                  value: s.subjectFontSize,
                  min: TimetableSettings.minSubjectFontSize,
                  max: TimetableSettings.maxSubjectFontSize,
                  onChanged: (v) =>
                      notifier.update((c) => c.copyWith(subjectFontSize: v)),
                ),
                _SizeSlider(
                  key: const ValueKey('detail-size-slider'),
                  label: l.settingsDetailSize,
                  value: s.detailFontSize,
                  min: TimetableSettings.minDetailFontSize,
                  max: TimetableSettings.maxDetailFontSize,
                  onChanged: (v) =>
                      notifier.update((c) => c.copyWith(detailFontSize: v)),
                ),
                AdaptiveSwitchTile(
                  key: const ValueKey('bold-subject'),
                  title: Text(l.settingsBoldSubject),
                  value: s.boldSubject,
                  onChanged: (v) =>
                      notifier.update((c) => c.copyWith(boldSubject: v)),
                ),
                AdaptiveSwitchTile(
                  key: const ValueKey('center-text'),
                  title: Text(l.settingsCenterText),
                  subtitle: Text(l.settingsCenterTextHint),
                  value: s.centerText,
                  onChanged: (v) =>
                      notifier.update((c) => c.copyWith(centerText: v)),
                ),
                _Section(l.settingsSectionLessons),
                AdaptiveSwitchTile(
                  key: const ValueKey('show-cancelled'),
                  title: Text(l.settingsShowCancelled),
                  value: s.showCancelled,
                  onChanged: (v) =>
                      notifier.update((c) => c.copyWith(showCancelled: v)),
                ),
                if (teacher)
                  AdaptiveSwitchTile(
                    key: const ValueKey('show-colleague-lessons'),
                    title: Text(l.teacherColleagueLessons),
                    subtitle: Text(l.teacherColleagueLessonsHint),
                    value: s.showColleagueLessons,
                    onChanged: (v) => notifier.update(
                      (c) => c.copyWith(showColleagueLessons: v),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Names of the languages the web version offers, each in itself.
const Map<String, String> _languageNames = {'en': 'English', 'de': 'Deutsch'};

/// Web only: the app's language (the browser's, or one picked here).
class _WebLanguageTile extends ConsumerWidget {
  const _WebLanguageTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final code = ref.watch(webLanguageProvider);
    return ListTile(
      key: const ValueKey('web-language'),
      leading: const Icon(Icons.language),
      title: Text(l.settingsLanguage),
      subtitle: Text(_languageNames[code] ?? l.settingsLanguageBrowser),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        final picked = await showDialog<(String?,)>(
          context: context,
          builder: (context) => SimpleDialog(
            title: Text(l.settingsLanguage),
            children: [
              for (final option in [null, ...webLanguageCodes])
                ListTile(
                  key: ValueKey('web-language-${option ?? 'browser'}'),
                  leading: Icon(
                    option == code
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  title: Text(
                    _languageNames[option] ?? l.settingsLanguageBrowser,
                  ),
                  onTap: () => Navigator.of(context).pop((option,)),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                child: Text(
                  l.settingsLanguageSynced,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        );
        if (picked == null || !context.mounted) return;
        ref.read(webLanguageProvider.notifier).set(picked.$1);
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _ColorTile extends StatelessWidget {
  const _ColorTile({
    required this.kind,
    required this.value,
    required this.defaultColor,
    required this.onChanged,
    this.mode,
    this.onModeChanged,
  });

  final LessonColorKind kind;
  final int? value;
  final Color defaultColor;
  final ValueChanged<int?> onChanged;

  /// Fill/border choice (special states only).
  final StateColorMode? mode;
  final ValueChanged<StateColorMode>? onModeChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = context.l10n;
    final color = value == null ? defaultColor : Color(value!);
    final hint = kind.hintOf(l);
    final hex = value == null
        ? l.settingsThemeDefault
        : '#${(value! & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
    return ListTile(
      key: ValueKey('color-${kind.name}'),
      leading: Container(
        key: ValueKey('swatch-${kind.name}'),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: cs.outlineVariant),
        ),
      ),
      title: Text(kind.labelOf(l)),
      // The fill/border choice sits right under the color, so it reads as
      // part of the row without squeezing the title on narrow phones.
      subtitle: mode == null
          ? Text(hint == null ? hex : '$hint · $hex')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hint != null) Text(hint),
                Text(hex),
                const SizedBox(height: 6),
                // Scales down instead of overflowing on very narrow screens.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: SegmentedButton<StateColorMode>(
                    key: ValueKey('mode-${kind.name}'),
                    showSelectedIcon: false,
                    style: const ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    segments: [
                      ButtonSegment(
                        value: StateColorMode.fill,
                        label: Text(l.settingsModeFill),
                        icon: const Icon(Icons.format_color_fill, size: 18),
                        tooltip: l.settingsModeFillTooltip,
                      ),
                      ButtonSegment(
                        value: StateColorMode.border,
                        label: Text(l.settingsModeBorder),
                        icon: const Icon(Icons.border_outer, size: 18),
                        tooltip: l.settingsModeBorderTooltip,
                      ),
                    ],
                    selected: {mode!},
                    onSelectionChanged: (sel) => onModeChanged?.call(sel.first),
                  ),
                ),
              ],
            ),
      trailing: value == null
          ? const Icon(Icons.chevron_right)
          : IconButton(
              tooltip: l.settingsKindResetColor(kind.name),
              icon: const Icon(Icons.restart_alt),
              onPressed: () => onChanged(null),
            ),
      onTap: () => showLessonColorPicker(
        context,
        title: l.settingsKindLessons(kind.name),
        value: value,
        defaultColor: defaultColor,
        onChanged: onChanged,
      ),
    );
  }
}

class _SizeSlider extends StatelessWidget {
  const _SizeSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
              Text('${value.round()} pt', style: theme.textTheme.labelLarge),
              const SizedBox(width: 8),
            ],
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: (max - min).round(),
            label: '${value.round()}',
            semanticFormatterCallback: (v) => '$label ${v.round()}',
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
