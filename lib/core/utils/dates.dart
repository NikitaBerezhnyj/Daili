/// Calendar days from [from] to [to]; a local `difference().inDays` is off by
/// one across a daylight saving change.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);
