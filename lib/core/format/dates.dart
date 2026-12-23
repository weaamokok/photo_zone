const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "3 Dec 2026".
String formatDay(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';

/// "3 Dec", for labels where the year is clear from context.
String formatShortDay(DateTime date) =>
    '${date.day} ${_months[date.month - 1]}';

/// Whole calendar days from [from] to [to]; negative when [to] is earlier.
int daysBetween(DateTime from, DateTime to) {
  final a = DateTime.utc(from.year, from.month, from.day);
  final b = DateTime.utc(to.year, to.month, to.day);
  return b.difference(a).inDays;
}

/// "today", "yesterday", "5 days ago", "tomorrow", "in 3 days".
String relativeDay(DateTime date, {required DateTime now}) {
  final days = daysBetween(now, date);
  return switch (days) {
    0 => 'today',
    -1 => 'yesterday',
    1 => 'tomorrow',
    < 0 => '${-days} days ago',
    _ => 'in $days days',
  };
}
