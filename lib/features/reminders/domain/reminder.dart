/// An offset before an occurrence: either [minutes] before it starts, or
/// [days] before its day at [atMinute] after midnight.
class Reminder {
  const Reminder.before(this.minutes) : days = 0, atMinute = null;
  const Reminder.onDay(this.days, int this.atMinute) : minutes = 0;

  final int minutes;
  final int days;
  final int? atMinute;

  DateTime momentFor(DateTime start) {
    final at = atMinute;
    return at == null
        ? start.subtract(Duration(minutes: minutes))
        : DateTime(start.year, start.month, start.day - days, 0, at);
  }

  @override
  bool operator ==(Object other) =>
      other is Reminder &&
      other.minutes == minutes &&
      other.days == days &&
      other.atMinute == atMinute;

  @override
  int get hashCode => Object.hash(minutes, days, atMinute);
}
