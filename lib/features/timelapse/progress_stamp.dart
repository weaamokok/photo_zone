import '../../core/format/dates.dart';

/// The unit a timeline counts in, picked from how long it spans so the
/// numbers stay small: a skin routine counts days, a haircut months.
enum StampUnit {
  day('Day'),
  week('Week'),
  month('Month');

  const StampUnit(this.label);

  final String label;

  /// Days for up to two weeks, weeks for up to four months, then months.
  static StampUnit forSpan(DateTime first, DateTime last) =>
      switch (daysBetween(first, last)) {
        < 14 => day,
        < 120 => week,
        _ => month,
      };

  /// How far into the timeline [date] is, counting the first as 1.
  int count(DateTime first, DateTime date) => switch (this) {
        day => daysBetween(first, date) + 1,
        week => daysBetween(first, date) ~/ 7 + 1,
        month => _wholeMonths(first, date) + 1,
      };

  /// Calendar months from [from] to [to], not counting one that hasn't
  /// reached [from]'s day yet.
  static int _wholeMonths(DateTime from, DateTime to) {
    final months = (to.year - from.year) * 12 + to.month - from.month;
    return to.day < from.day ? months - 1 : months;
  }
}

/// "Week 6" for a photo, counted from the first in its timeline.
class ProgressStamp {
  ProgressStamp._(this.unit, this.first);

  factory ProgressStamp.forTimeline(DateTime first, DateTime last) =>
      ProgressStamp._(StampUnit.forSpan(first, last), first);

  final StampUnit unit;
  final DateTime first;

  String label(DateTime date) => '${unit.label} ${unit.count(first, date)}';
}
