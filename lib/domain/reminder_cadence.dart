/// How often an album asks for its next progress photo.
///
/// Stored by [name] in the database, so renaming a value needs a migration;
/// adding one does not.
enum ReminderCadence {
  none(null, 'No reminder'),
  daily(Duration(days: 1), 'Every day'),
  weekly(Duration(days: 7), 'Every week'),
  biweekly(Duration(days: 14), 'Every 2 weeks'),
  monthly(Duration(days: 30), 'Every month');

  const ReminderCadence(this.interval, this.label);

  /// Time between two photos, or null when the album has no reminder.
  final Duration? interval;
  final String label;

  /// When the next photo is due after one taken at [lastTakenAt].
  DateTime? nextDueAfter(DateTime lastTakenAt) {
    final interval = this.interval;
    return interval == null ? null : lastTakenAt.add(interval);
  }
}
