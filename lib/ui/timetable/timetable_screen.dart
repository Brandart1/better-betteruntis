import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/favourites.dart';
import '../../core/accessibility.dart';
import '../../core/class_register.dart';
import '../../core/info.dart';
import '../../core/interfaces.dart';
import '../../core/lesson_notes.dart';
import '../../core/models.dart';
import '../../core/providers.dart';
import '../../core/settings.dart';
import '../../core/teacher_tools.dart';
import '../../l10n/l10n.dart';
import '../classreg/class_register_screen.dart';
import '../classreg/class_register_overview_screen.dart';
import '../classreg/exam_editor_screen.dart';
import '../classreg/grades_screen.dart';
import '../classreg/room_booking_screen.dart';
import '../export/export_sheet.dart';
import '../infocenter/absences_tab.dart' show showAbsenceDetails;
import '../infocenter/info_providers.dart';
import '../shell/app_drawer.dart' show isWebProvider;
import 'day_speech.dart';
import 'day_timeline.dart';
import 'lesson_details_sheet.dart';
import 'lesson_layout.dart';
import 'open_element.dart';
import 'timetable_absences.dart';
import 'timetable_providers.dart';
import 'timetable_utils.dart';
import 'viewing_target.dart';
import 'week_data_view.dart';
import 'week_grid.dart';

/// Week pager with a zoomed-in day mode. [target] null = the active
/// account's own timetable.
///
/// Tapping a day header zooms into that day (the column expands to full
/// width); in day mode the app bar shows the date, swiping moves between
/// days, and tapping the date (app bar or day header) or pressing back zooms
/// out to the week containing the current day. The app bar keeps the
/// drawer button in day mode (home and browsed timetables both get the
/// drawer); without a drawer the back arrow leaves day mode first.
///
/// Hardware keyboard (any platform): ← / → previous / next week (or day in
/// day mode), Home or T jumps to today, Escape leaves day mode. Ignored while
/// a text field has focus or a dialog/sheet is open; ↑ / ↓ keep scrolling.
class TimetableScreen extends ConsumerStatefulWidget {
  const TimetableScreen({
    super.key,
    this.target,
    this.onOpenElement,
    this.drawer,
    this.initialDate,
    this.initialDayView = false,
  });

  final TimetableTarget? target;

  /// Date to show first (null = today): another timetable opened from a
  /// lesson starts on the date the user was looking at.
  final DateTime? initialDate;

  /// Open [initialDate] in day view (the opener was in day view).
  final bool initialDayView;

  /// Navigation drawer (provided by the app shell for the home route).
  final Widget? drawer;
  final OpenElementCallback? onOpenElement;

  @override
  ConsumerState<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends ConsumerState<TimetableScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _weekController = PageController(initialPage: _page);

  /// Week page; in day mode the week containing [_day].
  late int _page = _pageOf(widget.initialDate ?? _thisWeek());

  /// Monday of the current week, fixed for the lifetime of the screen so page
  /// indices stay stable.
  final DateTime _origin = mondayOf(clock.now());

  /// Day mode: the displayed day (null = week mode).
  DateTime? _day;
  PageController? _dayController;

  /// Weekdays (1 = Mon) the day pager steps through; fixed per day session.
  List<int> _days = const [1, 2, 3, 4, 5];

  /// 0 = week, 1 = day; drives the expand/collapse transition.
  late final AnimationController _zoom = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );
  int _zoomColumn = 0;
  int _zoomColumns = 5;

  DateTime _weekStart(int page) => addDays(_origin, 7 * (page - kPagerOrigin));

  /// A day of the week shown as "this week": today, or next week's Monday
  /// once this school week is over (see [weekShownOn]).
  DateTime _thisWeek() => weekShownOn(clock.now(), _gridWeekdays);

  /// Week page of [date].
  int _pageOf(DateTime date) => kPagerOrigin + weekOffset(_origin, date);

  DateTime _dateForDayPage(int page) {
    final n = _days.length;
    final idx = page - kPagerOrigin;
    final week = (idx / n).floor();
    return addDays(_origin, week * 7 + _days[idx - week * n] - 1);
  }

  /// Day page of [date]; a day not in [_days] maps to the next shown day.
  int _dayPageFor(DateTime date) {
    var weeks = weekOffset(_origin, date);
    var pos = _days.indexWhere((d) => d >= date.weekday);
    if (pos == -1) {
      pos = 0;
      weeks++;
    }
    return kPagerOrigin + weeks * _days.length + pos;
  }

  /// Receives the keyboard shortcuts; autofocused so keys work right after
  /// the page loads (web) and re-focused after sheets, dialogs and the drawer.
  final _keyFocus = FocusNode(debugLabel: 'timetable-keys');

  /// Page a keyboard step is heading to while its animation runs, so quick
  /// repeated presses keep stepping instead of retargeting the same page.
  int? _keyTarget;

  /// Whether the navigation drawer is open: system back then closes it
  /// (the drawer's local history entry) instead of leaving day mode.
  bool _drawerOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpRequested());
  }

  /// Back from the background (maybe days later): rebuild so "today" (the
  /// Today button, the today column) is the real today again.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) setState(() {});
  }

  /// Opened from a notification: show the changed day ([timetableJumpProvider]).
  /// Waits (a few frames) until the pager is laid out.
  void _jumpRequested([int attempt = 0]) {
    if (!mounted || widget.target != null) return;
    final day = ref.read(timetableJumpProvider);
    if (day == null) return;
    final c = _day != null ? _dayController : _weekController;
    if (c == null || !c.hasClients) {
      if (attempt < 30) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _jumpRequested(attempt + 1),
        );
      }
      return;
    }
    ref.read(timetableJumpProvider.notifier).set(null);
    _goToDate(day);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _keyFocus.dispose();
    _weekController.dispose();
    _dayController?.dispose();
    _zoom.dispose();
    super.dispose();
  }

  void _animate(PageController c, int from, int to) {
    if (!c.hasClients) return;
    if ((to - from).abs() <= 2) {
      c.animateToPage(
        to,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      c.jumpToPage(to);
    }
  }

  void _goToWeek(int page) => _animate(_weekController, _page, page);

  /// Previous (-1) / next (+1) week, or day in day mode: the same pager
  /// animation as a swipe.
  void _step(int delta) {
    if (_zoom.isAnimating) return;
    final c = _day != null ? _dayController : _weekController;
    if (c == null || !c.hasClients) return;
    final pos = c.position;
    final current = pos.isScrollingNotifier.value && _keyTarget != null
        ? _keyTarget!
        : (c.page ?? c.initialPage.toDouble()).round();
    final to = current + delta;
    _keyTarget = to;
    _animate(c, current, to);
  }

  void _refocus() {
    if (mounted) _keyFocus.requestFocus();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    // A dialog, sheet or menu on top: leave keys to it.
    if (ModalRoute.of(context)?.isCurrent == false) {
      return KeyEventResult.ignored;
    }
    // Text fields need the arrow keys (and T) themselves.
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused != null &&
        (focused.widget is EditableText ||
            focused.findAncestorWidgetOfExactType<EditableText>() != null)) {
      return KeyEventResult.ignored;
    }
    final kb = HardwareKeyboard.instance;
    if (kb.isControlPressed || kb.isMetaPressed || kb.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      _step(-1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      _step(1);
      return KeyEventResult.handled;
    }
    if (event is KeyRepeatEvent) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.home || key == LogicalKeyboardKey.keyT) {
      if (kb.isShiftPressed) return KeyEventResult.ignored;
      _goToToday();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape && _day != null) {
      _exitDay();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Today button / T: today's day in day mode, "this week" in week mode.
  void _goToToday() => _goToDate(_day != null ? clock.now() : _thisWeek());

  void _goToDate(DateTime date) {
    if (_day != null) {
      _animate(_dayController!, _dayPageFor(_day!), _dayPageFor(date));
    } else {
      _goToWeek(_pageOf(date));
    }
  }

  void _enterDay(DateTime date, List<int> weekdays) {
    if (_day != null || _zoom.isAnimating) return;
    final days = {...weekdays, date.weekday}.toList()..sort();
    _days = days;
    _dayController?.dispose(); // its pager is unmounted (zoom is at 0)
    _dayController = PageController(initialPage: _dayPageFor(date));
    setState(() {
      _day = date;
      _zoomColumn = days.indexOf(date.weekday);
      _zoomColumns = days.length;
    });
    _zoom.forward();
  }

  void _exitDay() {
    final day = _day;
    if (day == null || _zoom.isAnimating) return;
    final page = _pageOf(day);
    if (_weekController.hasClients && page != _weekController.page?.round()) {
      _weekController.jumpToPage(page);
    }
    setState(() {
      _page = page;
      _day = null;
      _zoomColumn = _days.indexOf(day.weekday).clamp(0, _days.length - 1);
      _zoomColumns = _days.length;
    });
    _zoom.reverse();
  }

  void _onDayPageChanged(int p) {
    final d = _dateForDayPage(p);
    setState(() {
      _day = d;
      _page = _pageOf(d);
    });
  }

  Future<void> _pickDate() async {
    final now = clock.now();
    final initial =
        _day ??
        (_page == _pageOf(_thisWeek())
            ? weekShownOn(now, _gridWeekdays)
            : _weekStart(_page));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    _refocus();
    if (picked != null && mounted) _goToDate(picked);
  }

  /// Reads the shown day aloud: the day view's day, else today when it is in
  /// the shown week, else the week's first school day.
  Future<void> _speakDay(
    Account account,
    TimetableTarget target,
    DateTime weekStart,
  ) async {
    final speaker = ref.read(speakerProvider);
    if (speaker.speaking.value) {
      await speaker.stop();
      return;
    }
    final names = ref.read(nameResolverProvider).value;
    if (names == null) return;
    final today = dateOnly(clock.now());
    final weekdays = visibleWeekdays(names.timeGrid, const []);
    final date =
        _day ??
        (mondayOf(today) == weekStart
            ? today
            : addDays(weekStart, weekdays.first - 1));
    final List<Period> periods;
    try {
      periods = applyLessonNotes(
        await ref.read(
          rawWeekPeriodsProvider(WeekRequest(account, target, mondayOf(date)))
              .future,
        ),
        account.id,
        ref.read(lessonNotesProvider),
      );
    } catch (_) {
      return;
    }
    final a11y = ref.read(accessibilityProvider);
    if (!mounted) return;
    final lang = resolveSpeechLanguage(context, a11y.speechLanguage);
    await speaker.speak(
      daySpeech(
        date: date,
        periods: periods,
        names: names,
        language: lang,
        showCancelled: ref.read(timetableSettingsProvider).showCancelled,
      ),
      lang,
      rate: a11y.speechRate,
    );
  }

  bool _defaultDayChecked = false;

  /// Accessibility "day view by default" (or [TimetableScreen.initialDayView]):
  /// once the time grid is known, jump (without animation) to the start
  /// date's day view, or the next school day.
  void _maybeOpenDefaultDay(NameResolver? names, List<int> weekdays) {
    if (_defaultDayChecked || names == null) return;
    _defaultDayChecked = true;
    // The start week was picked before the time grid was known (as if
    // school ended on Friday); a school with Saturday lessons stays on the
    // current week on Saturday.
    if (widget.initialDate == null && _day == null) {
      final now = clock.now();
      final guessed = _pageOf(weekShownOn(now, const [1, 2, 3, 4, 5]));
      final actual = _pageOf(weekShownOn(now, weekdays));
      if (_page == guessed && actual != guessed) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _day != null || _page != guessed) return;
          if (_weekController.hasClients) _weekController.jumpToPage(actual);
          setState(() => _page = actual);
        });
      }
    }
    if (!widget.initialDayView &&
        !ref.read(accessibilityProvider).dayViewByDefault) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _day != null) return;
      var d = dateOnly(widget.initialDate ?? clock.now());
      for (var i = 0; i < 7 && !weekdays.contains(d.weekday); i++) {
        d = addDays(d, 1);
      }
      _enterDay(d, weekdays);
      _zoom.value = 1;
      setState(() => _page = _pageOf(d));
    });
  }

  /// The periods of [block] whose notes the sheet shows: the ones not
  /// cancelled, else all.
  static List<Period> _notesPeriods(LessonBlock block) {
    final held = block.periods.where((p) => !p.isCancelled).toList();
    return held.isEmpty ? block.periods : held;
  }

  /// Opens [t]'s timetable on the date shown here (day view stays day view).
  void _openElement(TimetableTarget t) {
    final open = widget.onOpenElement;
    if (open != null) return open(context, t);
    openElementAt(
      context,
      t,
      date: _day ?? _weekStart(_page),
      day: _day != null,
    );
  }

  Future<void> _showDetails(
    List<LessonBlock> blocks,
    int index,
    NameResolver names, [
    List<AbsenceItem> absences = const [],
  ]) async {
    final account = ref.read(activeAccountProvider).value;
    final target = widget.target ?? account?.personalTarget;
    // Teachers: class register of lessons in their own timetable.
    final ownTeacherTimetable =
        account != null &&
        hasClassRegister(account) &&
        target == TimetableTarget(ElementType.teacher, account.elementId);
    await showLessonDetails(
      context,
      blocks: blocks,
      index: index,
      names: names,
      // Own timetable: colleagues' lessons (faded) open read-only.
      ownTeacherId:
          account != null &&
              target != null &&
              isOwnTeacherTimetable(account, target)
          ? account.elementId
          : null,
      onOpenElement: _openElement,
      onOpenClassRegister: !ownTeacherTimetable
          ? null
          : (block) {
              final periods = block.periods
                  .where((p) => !p.isCancelled)
                  .toList();
              if (periods.isEmpty) return;
              final p = periods.first;
              openClassRegister(
                context,
                account: account,
                periods: periods,
                title: classRegLessonTitle(p, names),
                subtitle: classRegLessonSubtitle(
                  context,
                  periods.first.start,
                  periods.last.end,
                  p,
                  names,
                ),
              );
            },
      // Rooms of own lessons: replace / remove / add (before they start).
      onRoomAction: !ownTeacherTimetable
          ? null
          : (block, action) {
              final periods = block.periods
                  .where((p) => !p.isCancelled)
                  .toList();
              if (periods.isEmpty) return;
              final p = periods.first;
              runRoomAction(
                context,
                ref,
                account: account,
                periods: periods,
                action: action,
                title: classRegLessonTitle(p, names),
                subtitle: classRegLessonSubtitle(
                  context,
                  periods.first.start,
                  periods.last.end,
                  p,
                  names,
                ),
              );
            },
      // Teachers with the class register: the grades of an own lesson.
      onOpenGrades: !ownTeacherTimetable
          ? null
          : (block) {
              final periods = block.periods
                  .where((p) => !p.isCancelled && p.lessonId > 0)
                  .toList();
              if (periods.isEmpty) return;
              final p = periods.first;
              openGrades(
                context,
                account: account,
                lessonId: p.lessonId,
                title: classRegLessonTitle(p, names),
                date: p.start,
              );
            },
      // Teachers with the class register create exams on the server
      // instead of marking them on the device.
      onCreateExam: account == null || !hasClassRegister(account)
          ? null
          : (block) async {
              // No exams in supervisions or lessons without a class.
              final periods = block.periods
                  .where((p) => !p.isCancelled && p.canHoldExam)
                  .toList();
              if (periods.isEmpty) return;
              final messenger = ScaffoldMessenger.of(context);
              final l = context.l10n;
              final created = await openExamEditor(
                context,
                account: account,
                periods: periods,
              );
              if (created) {
                messenger.showSnackBar(
                  SnackBar(content: Text(l.teacherExamCreated)),
                );
              }
            },
      // Teachers' notes for pupils go to the server ("Info zur Stunde"), so
      // pupils and colleagues see them too.
      onEditLessonInfo: !ownTeacherTimetable
          ? null
          : (block) async {
              final periods = block.periods
                  .where((p) => !p.isCancelled)
                  .toList();
              if (periods.isEmpty) return;
              final before = periods.first.infoText.trim();
              final messenger = ScaffoldMessenger.of(context);
              final repo = ref.read(teacherToolsRepositoryProvider);
              final l = context.l10n;
              final text = await askLessonDetails(
                context,
                title: before.isEmpty
                    ? l.teacherPupilNotesAdd
                    : l.teacherPupilNotesEdit,
                initial: before,
                helper: l.teacherPupilNotesHelper,
              );
              if (text == null || text.trim() == before) return;
              try {
                await repo.setLessonInfo(account, periods, text);
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      text.trim().isEmpty
                          ? l.teacherPupilNotesRemoved
                          : l.teacherPupilNotesSaved,
                    ),
                  ),
                );
              } on UntisException catch (e) {
                messenger.showSnackBar(
                  SnackBar(content: Text(l.teacherNotesSaveError(e.message))),
                );
              }
            },
      // Notes for teachers (REST notesStaff): own lessons only, never for
      // pupils or parents. The non-cancelled periods, like the lesson info.
      staffNotes: !ownTeacherTimetable
          ? null
          : StaffNotesAccess(
              load: (block) => ref
                  .read(teacherToolsRepositoryProvider)
                  .staffNotes(account, _notesPeriods(block)),
              save: (block, text) => ref
                  .read(teacherToolsRepositoryProvider)
                  .setStaffNotes(account, _notesPeriods(block), text),
            ),
      absences: absences,
    );
    _refocus();
  }

  /// Opens the Info center's details of [a] (tapped absence strip).
  Future<void> _showAbsence(Account account, AbsenceItem a) async {
    final messenger = ScaffoldMessenger.of(context);
    final deletedText = context.l10n.timetableAbsenceDeleted;
    final deleted = await showAbsenceDetails(
      context,
      account,
      a,
      clock.now(),
      showAllAbsences: true,
    );
    if (deleted) {
      ref.invalidate(absencesProvider);
      messenger.showSnackBar(SnackBar(content: Text(deletedText)));
    }
    _refocus();
  }

  /// Pull-to-refresh of "My timetable" also reloads the absences shown in
  /// the week starting [weekStart]; null for other timetables.
  Future<void> Function()? _absenceRefresh(
    Account account,
    DateTime weekStart,
  ) {
    if (widget.target != null) return null;
    final q = absenceQueryFor(account, weekStart, clock.now());
    if (q == null) return null;
    return () => forceRefresh(ref, #absences, absencesProvider(q), q);
  }

  /// What this screen last published to [browseDateProvider].
  ({DateTime date, bool day})? _published;

  /// Whether this screen's route was on top at the last build.
  bool? _wasCurrent;

  /// Keeps all timetable screens on one date: the visible screen publishes
  /// the date it shows; a screen that becomes visible again (back button,
  /// "My timetable" in the drawer) moves to the date published meanwhile.
  void _syncShownDate() {
    final current = ModalRoute.of(context)?.isCurrent ?? true;
    final wasCurrent = _wasCurrent;
    _wasCurrent = current;
    if (!current) return;
    if (wasCurrent == false) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final shown = ref.read(browseDateProvider);
        if (shown != null && shown != _published) {
          _published = shown;
          _showLike(shown);
        }
      });
      return;
    }
    final shown = (date: _day ?? _weekStart(_page), day: _day != null);
    if (shown == _published) return;
    _published = shown;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(browseDateProvider.notifier).set(shown);
    });
  }

  /// Weekdays of the time grid as of the last build.
  List<int> _gridWeekdays = const [1, 2, 3, 4, 5];

  /// Moves to [shown]'s date and to its view (week or day), without the
  /// zoom animation: this screen is only just becoming visible again.
  void _showLike(({DateTime date, bool day}) shown) {
    if (shown.day == (_day != null)) return _goToDate(shown.date);
    _zoom.stop();
    final date = dateOnly(shown.date);
    final page = _pageOf(date);
    if (shown.day) {
      _zoom.value = 0;
      _enterDay(date, _gridWeekdays);
      _zoom.value = 1;
      setState(() => _page = page);
    } else {
      if (_weekController.hasClients) _weekController.jumpToPage(page);
      setState(() {
        _page = page;
        _day = null;
      });
      _zoom.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    _syncShownDate();
    final accountAsync = ref.watch(activeAccountProvider);
    final account = accountAsync.value;
    final names = ref.watch(nameResolverProvider).value;
    if (widget.target == null) {
      ref.listen(timetableJumpProvider, (_, day) {
        if (day != null) _jumpRequested();
      });
    }
    // Only this flag changes the layout; colors/fonts rebuild the cards only.
    final showCancelled = ref.watch(
      timetableSettingsProvider.select((s) => s.showCancelled),
    );

    if (account == null) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.timetableTitle)),
        body: Center(
          child: accountAsync.isLoading
              ? const CircularProgressIndicator()
              : Text(context.l10n.timetableNoAccount),
        ),
      );
    }
    final target = widget.target ?? account.personalTarget;
    if (target == null) {
      return Scaffold(
        drawer: widget.drawer,
        appBar: AppBar(title: Text(context.l10n.timetableTitle)),
        body: const NoPersonalTimetable(),
      );
    }
    // Parent accounts: "My timetable" is a child's; say whose.
    final child = widget.target == null ? account.activeChild : null;

    // Keep the neighbouring weeks subscribed so swiping shows data instantly.
    for (final p in [_page - 1, _page + 1]) {
      ref.listen(
        weekPeriodsProvider(WeekRequest(account, target, _weekStart(p))),
        (_, _) {},
      );
    }

    final theme = Theme.of(context);
    final weekdays = visibleWeekdays(
      names?.timeGrid ?? TimeGrid.fallback(),
      const [],
    );
    _gridWeekdays = weekdays;
    _maybeOpenDefaultDay(names, weekdays);
    final ws = _weekStart(_page);
    final element = widget.target == null
        ? null
        : names?.element(target.type, target.id);
    final day = _day;

    final Widget title;
    final bool atToday;
    if (day != null) {
      atToday = _dayPageFor(day) == _dayPageFor(clock.now());
      title = Semantics(
        button: true,
        hint: context.l10n.timetableBackToWeek,
        child: InkWell(
          key: const ValueKey('day-title'),
          onTap: _exitDay,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: _FittingLabel(
                    textKey: const ValueKey('day-label'),
                    candidates: [
                      for (final p in const [
                        'EEE, d MMM',
                        'd MMM',
                        'EEE d',
                        'd',
                      ])
                        dateFormat(context, p).format(day),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.unfold_less,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      atToday = _page == _pageOf(_thisWeek());
      final first = addDays(ws, weekdays.first - 1);
      final last = addDays(ws, weekdays.last - 1);
      title = _FittingLabel(
        textKey: const ValueKey('week-label'),
        candidates: [
          formatWeekRange(context, first, last),
          '${first.day}–${last.day}',
        ],
      );
    }

    final weekPager = PageView.builder(
      key: const ValueKey('week-pager'),
      controller: _weekController,
      onPageChanged: (p) => setState(() => _page = p),
      itemBuilder: (context, i) {
        final weekStart = _weekStart(i);
        return WeekDataView(
          key: ValueKey(weekStart),
          account: account,
          target: target,
          weekStart: weekStart,
          alsoRefresh: _absenceRefresh(account, weekStart),
          builder: (context, periods, names) => Consumer(
            builder: (context, ref, _) {
              // Own absences, in "My timetable" only.
              final absences = widget.target != null
                  ? const <AbsenceItem>[]
                  : ref.watch(
                      weekAbsencesProvider(WeekAbsences(account, weekStart)),
                    );
              final model = WeekModel.build(
                weekStart,
                periods,
                names,
                showCancelled: showCancelled,
                absences: absences,
              );
              return WeekGrid(
                model: model,
                names: names,
                onDayTap: (date) => _enterDay(date, model.weekdays),
                onLessonTap: (blocks, index) =>
                    _showDetails(blocks, index, names, absences),
                onAbsenceTap: (a) => _showAbsence(account, a),
              );
            },
          ),
        );
      },
    );

    final dayController = _dayController;
    final dayPager = dayController == null
        ? null
        : ColoredBox(
            color: theme.colorScheme.surface,
            child: PageView.builder(
              key: const ValueKey('day-pager'),
              controller: dayController,
              onPageChanged: _onDayPageChanged,
              itemBuilder: (context, i) {
                final d = _dateForDayPage(i);
                return WeekDataView(
                  key: ValueKey(d),
                  account: account,
                  target: target,
                  weekStart: mondayOf(d),
                  alsoRefresh: _absenceRefresh(account, mondayOf(d)),
                  builder: (context, periods, names) => Consumer(
                    builder: (context, ref, _) {
                      final absences = widget.target != null
                          ? const <AbsenceItem>[]
                          : ref.watch(
                              weekAbsencesProvider(
                                WeekAbsences(account, mondayOf(d)),
                              ),
                            );
                      return DayTimeline(
                        date: d,
                        periods: periods,
                        names: names,
                        showCancelled: showCancelled,
                        absences: absences,
                        onHeaderTap: _exitDay,
                        onLessonTap: (blocks, index) =>
                            _showDetails(blocks, index, names, absences),
                        onAbsenceTap: (a) => _showAbsence(account, a),
                      );
                    },
                  ),
                );
              },
            ),
          );

    final body = AnimatedBuilder(
      animation: _zoom,
      builder: (context, _) {
        final v = _zoom.value;
        final t = Curves.easeInOutCubic.transform(v);
        final align = Alignment(
          _zoomColumns <= 1 ? 0 : -1 + 2 * (_zoomColumn + 0.5) / _zoomColumns,
          -1,
        );
        return IgnorePointer(
          ignoring: _zoom.isAnimating,
          child: Stack(
            fit: StackFit.expand,
            children: [
              KeyedSubtree(
                key: const ValueKey('week-layer'),
                child: Offstage(
                  offstage: v >= 1,
                  child: Opacity(
                    opacity: (1 - t).clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: 1 + 0.06 * t,
                      alignment: align,
                      child: weekPager,
                    ),
                  ),
                ),
              ),
              if (v > 0 && dayPager != null)
                KeyedSubtree(
                  key: const ValueKey('day-layer'),
                  child: ClipRect(
                    clipper: _ColumnRevealClipper(
                      t: t,
                      column: _zoomColumn,
                      columns: _zoomColumns,
                      left: kTimeColumnWidth,
                    ),
                    child: Opacity(
                      opacity: Curves.easeOut.transform(
                        (v * 2).clamp(0.0, 1.0),
                      ),
                      child: dayPager,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );

    return ViewingTarget(
      target: target,
      ownTeacherId: isOwnTeacherTimetable(account, target)
          ? account.elementId
          : null,
      child: PopScope(
        canPop: day == null || _drawerOpen,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _exitDay();
        },
        child: Focus(
          focusNode: _keyFocus,
          autofocus: true,
          onKeyEvent: _onKey,
          child: Scaffold(
            drawer: widget.drawer,
            onDrawerChanged: (open) {
              if (open) {
                ref.read(browseDateProvider.notifier).set((
                  date: _day ?? _weekStart(_page),
                  day: _day != null,
                ));
              }
              setState(() => _drawerOpen = open);
              if (!open) _refocus();
            },
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title,
                  if (element != null)
                    Text(element.longName, style: theme.textTheme.labelMedium)
                  else if (child != null)
                    Text(
                      child.displayName,
                      key: const ValueKey('child-label'),
                      style: theme.textTheme.labelMedium,
                    ),
                ],
              ),
              actions: [
                if (ref.watch(
                  accessibilityProvider.select((a) => a.speakButton),
                ))
                  _SpeakButton(onSpeak: () => _speakDay(account, target, ws)),
                // Web version: visible previous/next buttons (the apps
                // swipe; arrow keys work everywhere).
                if (ref.watch(isWebProvider))
                  IconButton(
                    key: const ValueKey('timetable-prev'),
                    tooltip: day != null
                        ? context.l10n.timetablePreviousDay
                        : context.l10n.timetablePreviousWeek,
                    onPressed: () {
                      _step(-1);
                      _refocus();
                    },
                    icon: const Icon(Icons.chevron_left),
                  ),
                if (widget.target case final t?
                    when canBeFavourite(t.type) && !account.anonymous)
                  _FavouriteButton(account: account, target: t),
                IconButton(
                  tooltip: context.l10n.timetableToday,
                  onPressed: atToday ? null : _goToToday,
                  icon: const Icon(Icons.today),
                ),
                if (ref.watch(isWebProvider))
                  IconButton(
                    key: const ValueKey('timetable-next'),
                    tooltip: day != null
                        ? context.l10n.timetableNextDay
                        : context.l10n.timetableNextWeek,
                    onPressed: () {
                      _step(1);
                      _refocus();
                    },
                    icon: const Icon(Icons.chevron_right),
                  ),
                IconButton(
                  tooltip: context.l10n.timetableJumpToDate,
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_month),
                ),
                IconButton(
                  key: const ValueKey('export-action'),
                  tooltip: context.l10n.timetableExport,
                  onPressed: () async {
                    await showExportSheet(
                      context,
                      account: account,
                      target: target,
                      initialWeek: day ?? ws,
                      elementName: child?.displayName,
                    );
                    _refocus();
                  },
                  icon: const Icon(Icons.ios_share),
                ),
              ],
            ),
            body: body,
          ),
        ),
      ),
    );
  }
}

/// Clips the day layer from the tapped week column ([t] = 0) to the full
/// width ([t] = 1).
class _ColumnRevealClipper extends CustomClipper<Rect> {
  const _ColumnRevealClipper({
    required this.t,
    required this.column,
    required this.columns,
    required this.left,
  });

  final double t;
  final int column;
  final int columns;
  final double left;

  @override
  Rect getClip(Size size) {
    if (t >= 1) return Offset.zero & size;
    final colW = (size.width - left) / (columns < 1 ? 1 : columns);
    final from = Rect.fromLTWH(left + column * colW, 0, colW, size.height);
    return Rect.lerp(from, Offset.zero & size, t)!;
  }

  @override
  bool shouldReclip(_ColumnRevealClipper old) =>
      old.t != t ||
      old.column != column ||
      old.columns != columns ||
      old.left != left;
}

/// Shown instead of "My timetable" when the account has no timetable of its
/// own and no children to show (e.g. a parent account without linked pupils,
/// or one added before children were stored).
class NoPersonalTimetable extends StatelessWidget {
  const NoPersonalTimetable({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      key: const ValueKey('no-personal-timetable'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_busy_outlined,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.timetableNoPersonalTitle,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.timetableNoPersonalBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              key: const ValueKey('browse-timetables'),
              onPressed: () => GoRouter.maybeOf(context)?.push('/browse'),
              icon: const Icon(Icons.search),
              label: Text(context.l10n.shellBrowseTimetables),
            ),
          ],
        ),
      ),
    );
  }
}

/// Loudspeaker in the app bar; shows "stop" while reading.
class _SpeakButton extends ConsumerWidget {
  const _SpeakButton({required this.onSpeak});
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final speaker = ref.watch(speakerProvider);
    return ValueListenableBuilder<bool>(
      valueListenable: speaker.speaking,
      builder: (context, speaking, _) => IconButton(
        key: const ValueKey('speak-day'),
        tooltip: speaking
            ? context.l10n.timetableStopReading
            : context.l10n.timetableReadAloud,
        onPressed: onSpeak,
        icon: Icon(speaking ? Icons.stop_circle_outlined : Icons.volume_up),
      ),
    );
  }
}

/// The first of [candidates] (longest first) that fits on one line; app bar
/// titles on phones with large text (the burger and the action buttons leave
/// little room; the full date is in the day header below).
class _FittingLabel extends StatelessWidget {
  const _FittingLabel({required this.textKey, required this.candidates});

  final Key textKey;
  final List<String> candidates;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        var text = candidates.last;
        for (final c in candidates) {
          final painter = TextPainter(
            text: TextSpan(text: c, style: style),
            textDirection: direction,
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          final fits = painter.width <= constraints.maxWidth;
          painter.dispose();
          if (fits) {
            text = c;
            break;
          }
        }
        return Text(
          text,
          key: textKey,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}

/// Star in the app bar of a class or teacher timetable opened from
/// "Browse timetables": adds it to (or removes it from) the favourites
/// listed first there.
class _FavouriteButton extends ConsumerWidget {
  const _FavouriteButton({required this.account, required this.target});
  final Account account;
  final TimetableTarget target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(
      favouritesProvider.select(
        (f) =>
            f[account.id]?.contains(favouriteKey(target.type, target.id)) ??
            false,
      ),
    );
    return IconButton(
      key: const ValueKey('timetable-favourite'),
      tooltip: on
          ? context.l10n.timetableRemoveFavourite
          : context.l10n.timetableAddFavourite,
      isSelected: on,
      icon: const Icon(Icons.star_border),
      selectedIcon: const Icon(Icons.star),
      onPressed: () => ref
          .read(favouritesProvider.notifier)
          .toggle(account.id, target.type, target.id),
    );
  }
}
