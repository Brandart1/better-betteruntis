/// Read-aloud text for one day of a timetable ("First lesson: Maths with
/// Anna Müller in room R101. …"), in the speech language (English or
/// German, independent of the app's language), plus the text-to-speech
/// engine wrapper.
library;

import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show BuildContext, Localizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../core/accessibility.dart';
import '../../core/interfaces.dart';
import '../../core/models.dart';
import '../../l10n/l10n.dart';
import 'lesson_layout.dart';
import 'timetable_utils.dart';

/// [language] resolved against the app's language at [context]: "system"
/// follows the UI language (which follows the device), so the voice speaks
/// the language the app shows.
SpeechLanguage resolveSpeechLanguage(
  BuildContext context,
  SpeechLanguage language,
) => language.resolve(
  (Localizations.maybeLocaleOf(context) ?? PlatformDispatcher.instance.locale)
      .languageCode,
);

/// The strings of the (resolved) speech [language].
AppLocalizations speechL10n(SpeechLanguage language) =>
    l10nFor([Locale(language.resolve('en').name)]);

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Names that are placeholders rather than real names ("?", "#12").
bool _usable(String n) {
  final t = n.trim();
  return t.isNotEmpty && t != '?' && !RegExp(r'^#-?\d+$').hasMatch(t);
}

/// "a", "a and b", "a, b and c".
String _joinAnd(List<String> parts, AppLocalizations l) =>
    switch (parts.length) {
      0 => '',
      1 => parts.first,
      _ => l.timetableSpeechList(
        parts.sublist(0, parts.length - 1).join(', '),
        parts.last,
      ),
    };

/// Lesson numbers of [b] (one per period, e.g. 2 and 3 for a double
/// lesson). From the school's time grid when every period starts in one of
/// its units (the unit's label if it is a number, else its position), else
/// counted from the day's own lessons: the n-th distinct start time is
/// lesson n. Parallel lessons share a number.
List<int> lessonNumbersOf(
  TimeGrid grid,
  LessonBlock b,
  Iterable<Period> dayPeriods,
) {
  final starts = {for (final p in b.periods) minuteOfDay(p.start)}.toList()
    ..sort();
  if (!grid.isFallback) {
    final units = [...unitsFor(grid, b.start.weekday)]
      ..sort((x, y) => x.start.compareTo(y.start));
    final labelsAreNumbers = units.every(
      (u) => (int.tryParse(u.label.trim()) ?? 0) > 0,
    );
    final nums = <int>{};
    for (final s in starts) {
      // A lesson may start a few minutes after its unit (late grids).
      final i = units.indexWhere((u) => s >= u.start - 5 && s < u.end);
      if (i < 0) {
        nums.clear();
        break;
      }
      // Several units in one period (a 90-minute double): count them all.
      final end = b.periods
          .where((p) => minuteOfDay(p.start) == s)
          .map((p) => minuteOfDay(p.end))
          .reduce((a, c) => a > c ? a : c);
      for (var k = i; k < units.length && units[k].start < end; k++) {
        nums.add(labelsAreNumbers ? int.parse(units[k].label.trim()) : k + 1);
      }
    }
    if (nums.isNotEmpty) return nums.toList()..sort();
  }
  final dayStarts = {for (final p in dayPeriods) minuteOfDay(p.start)}.toList()
    ..sort();
  return [for (final s in starts) dayStarts.indexOf(s) + 1];
}

/// "First lesson", "First and second lesson", "Lessons 3 to 5".
String _when(AppLocalizations l, List<int> nums) {
  final first = nums.first, last = nums.last;
  final ordinals = l.timetableSpeechOrdinals.split(',');
  String ord(int n) => n <= ordinals.length ? ordinals[n - 1].trim() : '$n.';
  if (nums.length == 1) return _cap(l.timetableSpeechLesson(ord(first)));
  if (nums.length == 2) {
    return _cap(
      l.timetableSpeechLesson(l.timetableSpeechList(ord(first), ord(last))),
    );
  }
  return _cap(l.timetableSpeechLessonsRange(first, last));
}

/// The text read aloud for [date] in [language] (a resolved one, en or de;
/// [SpeechLanguage.system] reads English): the date, then one sentence per
/// lesson (subjects, teachers, rooms; cancelled / substitution / exam / the
/// user's own homework), or "No lessons" / the holiday. Weekday and month
/// names come from intl's date symbols of that language.
String daySpeech({
  required DateTime date,
  required List<Period> periods,
  required NameResolver names,
  required SpeechLanguage language,
  bool showCancelled = true,
}) {
  final l = speechL10n(language);
  final out = <String>[
    l.timetableSpeechDate(
      localeDateFormat('EEEE', l.localeName).format(date),
      date.day,
      localeDateFormat('MMMM', l.localeName).format(date),
    ),
  ];
  final holiday = holidayOn(names.holidays, date);
  // Numbering counts every lesson of the day, also hidden cancelled ones.
  final dayPeriods = periods.where((p) => sameDay(p.start, date)).toList();
  final blocks = layoutDay(
    dayPeriods.where((p) => showCancelled || !p.isCancelled),
  )..sort((a, b) => a.start.compareTo(b.start));
  if (blocks.isEmpty) {
    out.add(
      holiday != null
          ? l.timetableSpeechHoliday(
              holiday.longName.isNotEmpty ? holiday.longName : holiday.name,
            )
          : l.timetableSpeechNoLessons,
    );
    return out.join(' ');
  }
  for (final b in blocks) {
    final p = b.first;
    List<String> current(ElementType t, {bool long = true}) => [
      for (final r in p.ofType(t))
        if (r.change != ElementChange.removed)
          long ? names.longName(r) : names.shortName(r),
    ].where(_usable).toSet().toList();
    final subjects = current(ElementType.subject);
    final teachers = current(ElementType.teacher);
    final rooms = current(ElementType.room, long: false);
    var what = _joinAnd(
      subjects.isNotEmpty
          ? subjects
          : [if (_usable(p.lessonText)) p.lessonText],
      l,
    );
    if (teachers.isNotEmpty) {
      what = l.timetableSpeechWithTeachers(what, _joinAnd(teachers, l)).trim();
    }
    if (rooms.isNotEmpty) {
      what = l.timetableSpeechInRooms(what, _joinAnd(rooms, l)).trim();
    }
    final notes = [
      if (b.isCancelled)
        l.timetableSpeechCancelled
      else ...[
        if (b.isExam) l.timetableSpeechExam,
        if (b.isIrregular) l.timetableSpeechSubstitution,
      ],
      if (b.periods.any((q) => q.userHomework.isNotEmpty))
        l.timetableSpeechHomework,
    ];
    final sentence = [if (what.isNotEmpty) what, ...notes].join(', ');
    final nums = lessonNumbersOf(names.timeGrid, b, dayPeriods);
    out.add(l.timetableSpeechSentence(_when(l, nums), sentence));
  }
  return out.join(' ');
}

/// Speaks text with the operating system's text-to-speech engine.
abstract interface class Speaker {
  /// [rate]: speed factor, 1.0 = the engine's normal speed (0.5–2.0).
  Future<void> speak(String text, SpeechLanguage language, {double rate = 1});
  Future<void> stop();

  /// Whether something is being read right now.
  ValueListenable<bool> get speaking;
}

/// The flutter_tts rate for speed factor [factor]: iOS/macOS treat 0.5 as
/// normal speed (range 0–1), Android and the web 1.0 (2.0 = double).
double engineRate(double factor, TargetPlatform platform) {
  final f = factor.clamp(0.5, 2.0);
  return switch (platform) {
    TargetPlatform.iOS || TargetPlatform.macOS => (0.5 * f).clamp(0.0, 1.0),
    _ => f,
  };
}

class TtsSpeaker implements Speaker {
  TtsSpeaker() {
    _tts.setCompletionHandler(() => _speaking.value = false);
    _tts.setCancelHandler(() => _speaking.value = false);
    _tts.setErrorHandler((_) => _speaking.value = false);
  }

  final _tts = FlutterTts();
  final _speaking = ValueNotifier(false);

  @override
  ValueListenable<bool> get speaking => _speaking;

  @override
  Future<void> speak(
    String text,
    SpeechLanguage language, {
    double rate = 1,
  }) async {
    await _tts.stop();
    try {
      await _tts.setLanguage(language.voiceTag);
    } catch (_) {
      // Voice not installed: the engine keeps its default voice.
    }
    try {
      await _tts.setSpeechRate(engineRate(rate, defaultTargetPlatform));
    } catch (_) {
      // Keep the engine's speed.
    }
    _speaking.value = true;
    await _tts.speak(text);
  }

  @override
  Future<void> stop() async {
    _speaking.value = false;
    await _tts.stop();
  }
}

/// Overridden with a fake in tests.
final speakerProvider = Provider<Speaker>((ref) {
  final s = TtsSpeaker();
  ref.onDispose(s.stop);
  return s;
});
