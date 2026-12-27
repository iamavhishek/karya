import 'package:intl/intl.dart';

final DateFormat _day = DateFormat.MMMd();
final DateFormat _dayYear = DateFormat.yMMMd();
final DateFormat _time = DateFormat.jm();

/// "Dec 25", with the year when it is not this year.
String formatDay(DateTime d) =>
    (d.year == DateTime.now().year ? _day : _dayYear).format(d);

/// "Today", "Tomorrow" or "Yesterday", otherwise [formatDay].
String formatNearDay(DateTime d) => switch (daysUntil(d)) {
  0 => 'Today',
  1 => 'Tomorrow',
  -1 => 'Yesterday',
  _ => formatDay(d),
};

String formatDateTime(DateTime d) => '${formatDay(d)}, ${_time.format(d)}';

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whole calendar days from today to [d]; negative in the past.
int daysUntil(DateTime d) {
  final now = DateTime.now();
  return DateTime.utc(
    d.year,
    d.month,
    d.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
}

/// "1 task", "2 tasks".
String plural(int n, String noun) =>
    n == 1 ? '1 $noun' : '$n ${noun == 'person' ? 'people' : '${noun}s'}';

/// "Undone: Move APP-3 to Done", and what was left alone.
String describeUndo(({String label, int kept}) undo) => [
  'Undone: ${undo.label}.',
  if (undo.kept > 0)
    '${plural(undo.kept, 'change')} kept, because of newer work.',
].join(' ');
