import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/accessibility.dart';
import '../../l10n/l10n.dart';
import '../timetable/day_speech.dart';
import '../common/large_text.dart';

/// Accessibility options. Reachable from the login screen and the drawer, so
/// they can be set before the first login.
class AccessibilityScreen extends ConsumerWidget {
  const AccessibilityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(accessibilityProvider);
    final notifier = ref.read(accessibilityProvider.notifier);
    final theme = Theme.of(context);
    final l = context.l10n;
    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.accessibilityTitle)),
      body: ListView(
        children: [
          section(l.accessibilityHighContrast),
          RadioGroup<ContrastMode>(
            groupValue: a.contrast,
            onChanged: (v) => notifier.update((s) => s.copyWith(contrast: v)),
            child: Column(
              children: [
                RadioListTile<ContrastMode>(
                  key: const ValueKey('contrast-off'),
                  value: ContrastMode.off,
                  title: Text(l.accessibilityContrastOff),
                  subtitle: Text(l.accessibilityContrastOffSubtitle),
                ),
                RadioListTile<ContrastMode>(
                  key: const ValueKey('contrast-light'),
                  value: ContrastMode.light,
                  title: Text(l.accessibilityContrastLight),
                  subtitle: Text(l.accessibilityContrastLightSubtitle),
                ),
                RadioListTile<ContrastMode>(
                  key: const ValueKey('contrast-dark'),
                  value: ContrastMode.dark,
                  title: Text(l.accessibilityContrastDark),
                  subtitle: Text(l.accessibilityContrastDarkSubtitle),
                ),
              ],
            ),
          ),
          section(l.accessibilityTextSize),
          _TextSizeTile(
            value: a.textScale,
            onChanged: (v) => notifier.update((s) => s.copyWith(textScale: v)),
          ),
          section(l.accessibilityTimetable),
          AdaptiveSwitchTile(
            key: const ValueKey('a11y-day-view'),
            title: Text(l.accessibilityDayView),
            subtitle: Text(l.accessibilityDayViewSubtitle),
            value: a.dayViewByDefault,
            onChanged: (v) =>
                notifier.update((s) => s.copyWith(dayViewByDefault: v)),
          ),
          AdaptiveSwitchTile(
            key: const ValueKey('a11y-large-headers'),
            title: Text(l.accessibilityLargeHeaders),
            subtitle: Text(l.accessibilityLargeHeadersSubtitle),
            value: a.largeDayHeaders,
            onChanged: (v) =>
                notifier.update((s) => s.copyWith(largeDayHeaders: v)),
          ),
          section(l.accessibilityReadAloud),
          AdaptiveSwitchTile(
            key: const ValueKey('a11y-speak'),
            secondary: const Icon(Icons.volume_up),
            title: Text(l.accessibilitySpeakButton),
            subtitle: Text(l.accessibilitySpeakButtonSubtitle),
            value: a.speakButton,
            onChanged: (v) =>
                notifier.update((s) => s.copyWith(speakButton: v)),
          ),
          _SpeechLanguageTile(
            enabled: a.speakButton,
            value: a.speechLanguage,
            onChanged: (v) =>
                notifier.update((s) => s.copyWith(speechLanguage: v)),
          ),
          _SpeedTile(
            enabled: a.speakButton,
            value: a.speechRate,
            onChanged: (v) => notifier.update((s) => s.copyWith(speechRate: v)),
          ),
          if (a.speakButton)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: const ValueKey('a11y-test-voice'),
                  icon: const Icon(Icons.record_voice_over_outlined),
                  label: Text(l.accessibilityTestVoice),
                  onPressed: () {
                    final lang = resolveSpeechLanguage(
                      context,
                      a.speechLanguage,
                    );
                    ref
                        .read(speakerProvider)
                        .speak(
                          speechL10n(lang).accessibilityTestVoiceSample,
                          lang,
                          rate: a.speechRate,
                        );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Slider over [AccessibilitySettings.textScales] with a live sample.
class _TextSizeTile extends StatelessWidget {
  const _TextSizeTile({required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  static List<String> _labelsOf(AppLocalizations l) => [
    l.accessibilityTextSizeSmall,
    l.accessibilityTextSizeDefault,
    l.accessibilityTextSizeLarge,
    l.accessibilityTextSizeLarger,
    l.accessibilityTextSizeLargest,
  ];

  @override
  Widget build(BuildContext context) {
    const steps = AccessibilitySettings.textScales;
    final labels = _labelsOf(context.l10n);
    var i = steps.indexOf(value);
    if (i < 0) i = steps.indexOf(1.0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.text_decrease, size: 20),
              Expanded(
                child: Slider(
                  key: const ValueKey('a11y-text-size'),
                  value: i.toDouble(),
                  max: steps.length - 1.0,
                  divisions: steps.length - 1,
                  label: labels[i],
                  semanticFormatterCallback: (v) => labels[v.round()],
                  onChanged: (v) => onChanged(steps[v.round()]),
                ),
              ),
              const Icon(Icons.text_increase, size: 28),
            ],
          ),
          Text(
            '${labels[i]} · ${(steps[i] * 100).round()} %',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.accessibilityTextSample,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

/// Voice speed slider over [AccessibilitySettings.speechRates] (50–200 %).
class _SpeedTile extends StatelessWidget {
  const _SpeedTile({
    required this.enabled,
    required this.value,
    required this.onChanged,
  });

  final bool enabled;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    const steps = AccessibilitySettings.speechRates;
    var i = steps.indexOf(value);
    if (i < 0) i = steps.indexOf(1.0);
    String pct(double r) => '${(r * 100).round()} %';
    return ListTile(
      enabled: enabled,
      title: Text(context.l10n.accessibilityVoiceSpeed(pct(steps[i]))),
      subtitle: Row(
        children: [
          const Icon(Icons.slow_motion_video, size: 20),
          Expanded(
            child: Slider(
              key: const ValueKey('a11y-speech-rate'),
              value: i.toDouble(),
              max: steps.length - 1.0,
              divisions: steps.length - 1,
              label: pct(steps[i]),
              semanticFormatterCallback: (v) => pct(steps[v.round()]),
              onChanged: enabled ? (v) => onChanged(steps[v.round()]) : null,
            ),
          ),
          const Icon(Icons.speed, size: 20),
        ],
      ),
    );
  }
}

/// "Voice language" with its dropdown; with large text the dropdown moves
/// below the label (beside it, it squeezes the label to a letter per line).
class _SpeechLanguageTile extends StatelessWidget {
  const _SpeechLanguageTile({
    required this.enabled,
    required this.value,
    required this.onChanged,
  });

  final bool enabled;
  final SpeechLanguage value;
  final ValueChanged<SpeechLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    final stacked = isLargeText(context);
    final dropdown = DropdownButton<SpeechLanguage>(
      value: value,
      // Stacked: as wide as the tile, long names end in "…".
      isExpanded: stacked,
      onChanged: !enabled
          ? null
          : (v) {
              if (v != null) onChanged(v);
            },
      items: [
        DropdownMenuItem(
          value: SpeechLanguage.system,
          child: Text(context.l10n.accessibilityDeviceLanguage),
        ),
        const DropdownMenuItem(
          value: SpeechLanguage.en,
          child: Text('English'),
        ),
        const DropdownMenuItem(
          value: SpeechLanguage.de,
          child: Text('Deutsch'),
        ),
      ],
    );
    final subtitle = Text(context.l10n.accessibilityVoiceLanguageSubtitle);
    return ListTile(
      key: const ValueKey('a11y-speech-language'),
      enabled: enabled,
      title: Text(context.l10n.accessibilityVoiceLanguage),
      subtitle: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [subtitle, dropdown],
            )
          : subtitle,
      trailing: stacked ? null : dropdown,
    );
  }
}
