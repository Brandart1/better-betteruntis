import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/models.dart';

/// Opens another element's timetable (teacher, class, room chip).
typedef OpenElementCallback = void Function(
  BuildContext context,
  TimetableTarget target,
);

/// Default: go_router route `/timetable/:type/:id` (type = [ElementType.apiName]).
void defaultOpenElement(BuildContext context, TimetableTarget t) =>
    context.push(elementLocation(t));

/// Opens [t]'s timetable on [date] (in day view when [day]).
void openElementAt(
  BuildContext context,
  TimetableTarget t, {
  DateTime? date,
  bool day = false,
}) => context.push(elementLocation(t, date: date, day: day));

/// `/timetable/:type/:id[?date=yyyy-MM-dd[&view=day]]`.
String elementLocation(TimetableTarget t, {DateTime? date, bool day = false}) {
  final path = '/timetable/${t.type.apiName}/${t.id}';
  if (date == null) return path;
  String two(int n) => n.toString().padLeft(2, '0');
  final d = '${date.year}-${two(date.month)}-${two(date.day)}';
  return '$path?date=$d${day ? '&view=day' : ''}';
}

/// The `date` query parameter of [elementLocation] (null if absent/invalid).
DateTime? parseElementDate(String? s) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s ?? '');
  if (m == null) return null;
  return DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
}
