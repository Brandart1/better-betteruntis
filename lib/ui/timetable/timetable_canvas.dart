import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/info.dart';
import '../../core/interfaces.dart';
import '../../core/models.dart';
import 'grid_background.dart';
import 'holiday_block.dart';
import 'lesson_card.dart';
import 'lesson_layout.dart';
import 'now_indicator.dart';
import 'timetable_absences.dart';
import 'timetable_utils.dart';

/// Called with the blocks overlapping the tapped one and the tapped index.
typedef LessonTapCallback = void Function(List<LessonBlock> blocks, int index);

/// Data of one displayed day column.
class DayColumnData {
  const DayColumnData(
    this.date,
    this.blocks,
    this.holiday, {
    this.absences = const [],
  });
  final DateTime date;
  final List<LessonBlock> blocks;
  final Holiday? holiday;

  /// The viewer's own absences on this day ("My timetable" only).
  final List<AbsenceSpan> absences;
}

/// Time-positioned lesson area shared by the week grid and the day view:
/// a single [Stack] of absolutely positioned children over one background
/// painter, inside an always-scrollable vertical scroll view (so pull-to-
/// refresh works). Fits the viewport height unless that would make lessons
/// shorter than [minPxPerMinute].
///
/// Past days and the part of today that is over get a grey tint; lessons that
/// have ended are drawn muted. The canvas rebuilds itself when the next
/// displayed lesson ends (a few times a day, not every minute).
class TimetableCanvas extends StatefulWidget {
  const TimetableCanvas({
    super.key,
    required this.days,
    required this.names,
    required this.startMinute,
    required this.endMinute,
    required this.timeColumnWidth,
    this.minPxPerMinute = 0.8,
    this.detailed = false,
    this.onLessonTap,
    this.onAbsenceTap,
  });

  final List<DayColumnData> days;
  final NameResolver names;
  final int startMinute;
  final int endMinute;
  final double timeColumnWidth;
  final double minPxPerMinute;
  final bool detailed;
  final LessonTapCallback? onLessonTap;

  /// Called when the strip of an absence is tapped.
  final ValueChanged<AbsenceItem>? onAbsenceTap;

  @override
  State<TimetableCanvas> createState() => _TimetableCanvasState();
}

class _TimetableCanvasState extends State<TimetableCanvas> {
  Timer? _timer;

  List<DayColumnData> get days => widget.days;
  NameResolver get names => widget.names;
  int get startMinute => widget.startMinute;
  int get endMinute => widget.endMinute;
  double get timeColumnWidth => widget.timeColumnWidth;
  double get minPxPerMinute => widget.minPxPerMinute;
  bool get detailed => widget.detailed;
  LessonTapCallback? get onLessonTap => widget.onLessonTap;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Rebuild when the next displayed lesson ends, so it gets dimmed.
  void _scheduleNextEnd(DateTime now) {
    _timer?.cancel();
    _timer = null;
    DateTime? next;
    for (final d in days) {
      for (final b in d.blocks) {
        if (b.end.isAfter(now) && (next == null || b.end.isBefore(next))) {
          next = b.end;
        }
      }
    }
    if (next == null) return;
    final wait = next.difference(now) + const Duration(seconds: 1);
    // Far-future lessons: the canvas is rebuilt long before (page changes,
    // refreshes); no need for a day-long timer.
    if (wait > const Duration(hours: 18)) return;
    _timer = Timer(wait, () {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final minutes = math.max(1, endMinute - startMinute);
        final ppm = math.max(minPxPerMinute, c.maxHeight / minutes);
        final scale = TimeScale(startMinute, endMinute, ppm);
        final height = math.max(c.maxHeight, scale.height);
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            width: c.maxWidth,
            height: height,
            child: _stack(context, scale, c.maxWidth, height),
          ),
        );
      },
    );
  }

  Widget _stack(
    BuildContext context,
    TimeScale scale,
    double width,
    double height,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final colW = (width - timeColumnWidth) / math.max(1, days.length);
    final now = DateTime.now();
    final today = dateOnly(now);
    _scheduleNextEnd(now);
    final pastTint = pastTintOf(cs);
    final pastSurface = pastSurfaceOf(cs);
    final units = days.isEmpty
        ? const <TimeUnit>[]
        : unitsFor(names.timeGrid, days.first.date.weekday);
    final todayCol = days.indexWhere((d) => sameDay(d.date, today));
    final pastCols = days.where((d) => d.date.isBefore(today)).length;
    const gap = 1.5;

    final children = <Widget>[
      Positioned.fill(
        child: CustomPaint(
          painter: GridBackgroundPainter(
            scale: scale,
            units: units,
            left: timeColumnWidth,
            columnWidth: colW,
            columns: days.length,
            pastColumns: pastCols,
            todayColumn: todayCol,
            lineColor: cs.outlineVariant.withValues(alpha: 0.5),
            pastTint: pastTint,
            todayTint: cs.primary.withValues(alpha: 0.05),
          ),
        ),
      ),
      if (todayCol >= 0)
        TodayPastTint(
          scale: scale,
          left: timeColumnWidth + todayCol * colW,
          width: colW,
          height: height,
          color: pastTint,
        ),
      for (final u in units)
        Positioned(
          left: 0,
          width: timeColumnWidth,
          top: scale.y(u.start),
          height: math.max(0, scale.y(u.end) - scale.y(u.start)),
          child: _UnitLabel(unit: u, large: detailed),
        ),
    ];

    final usedKeys = <String>{};
    for (var i = 0; i < days.length; i++) {
      final day = days[i];
      final x = timeColumnWidth + i * colW;
      if (day.holiday != null) {
        children.add(
          Positioned(
            left: x + gap,
            width: colW - 2 * gap,
            top: gap,
            height: height - 2 * gap,
            child: HolidayBlock(holiday: day.holiday!),
          ),
        );
      }
      // Own absences: a strip at the left edge of the column; the lessons
      // it covers move aside for it.
      final stripW = absenceStripWidth(detailed: detailed);
      for (final s in day.absences) {
        final extent = absenceExtent(
          s,
          startMinute,
          endMinute,
          scale.pxPerMinute,
        );
        if (extent == null) continue;
        final onTap = widget.onAbsenceTap;
        children.add(
          Positioned(
            key: ValueKey('absence-strip-${s.absence.id}-${day.date.weekday}'),
            left: x + gap,
            width: stripW - gap,
            top: extent.$1 + gap,
            height: math.max(4, extent.$2 - 2 * gap),
            child: AbsenceStrip(
              absence: s.absence,
              detailed: detailed,
              onTap: onTap == null ? null : () => onTap(s.absence),
            ),
          ),
        );
      }
      for (var j = 0; j < day.blocks.length; j++) {
        final b = day.blocks[j];
        final subW = colW / b.columns;
        final top = scale.yOf(b.start);
        final bottom = sameDay(b.start, b.end) ? scale.yOf(b.end) : height;
        final inset =
            b.column == 0 && day.absences.any((s) => s.covers(b.start, b.end))
            ? stripW - gap
            : 0.0;
        children.add(
          Positioned(
            // Supervisions and other extra periods may share an id: a
            // repeated one gets day and position added (duplicate keys
            // would drop cards).
            key: ValueKey(
              usedKeys.add('lesson-${b.first.id}')
                  ? 'lesson-${b.first.id}'
                  : 'lesson-${b.first.id}-$i-$j',
            ),
            left: x + b.column * subW + gap + inset,
            width: math.max(0, subW - 2 * gap - inset),
            top: top + gap,
            height: math.max(4, bottom - top - 2 * gap),
            child: LessonCard(
              block: b,
              names: names,
              detailed: detailed,
              past: !b.end.isAfter(now),
              pastSurface: pastSurface,
              onTap: onLessonTap == null
                  ? null
                  : () {
                      final pages = overlappingBlocks(day.blocks, b);
                      onLessonTap!(pages, pages.indexOf(b));
                    },
            ),
          ),
        );
      }
    }
    if (todayCol >= 0) {
      children.add(
        NowIndicator(
          scale: scale,
          left: timeColumnWidth + todayCol * colW,
          width: colW,
        ),
      );
    }
    return Stack(clipBehavior: Clip.hardEdge, children: children);
  }
}

class _UnitLabel extends StatelessWidget {
  const _UnitLabel({required this.unit, required this.large});
  final TimeUnit unit;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: unit.label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: large ? 14 : 12,
                color: cs.onSurface,
              ),
            ),
            TextSpan(
              text: '\n${hhmm(unit.start)}',
              style: TextStyle(
                fontSize: large ? 11 : 9,
                color: cs.onSurfaceVariant,
              ),
            ),
            if (large)
              TextSpan(
                text: '\n${hhmm(unit.end)}',
                style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
              ),
          ],
        ),
        textAlign: TextAlign.center,
        overflow: TextOverflow.clip,
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
      ),
    );
  }
}
