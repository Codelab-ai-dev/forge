/// A calendar date without time or time zone.
///
/// Training days are calendar concepts: a session scheduled for Monday stays
/// on Monday even if the device changes time zone. Persisted as `yyyy-MM-dd`.
class LocalDate implements Comparable<LocalDate> {
  LocalDate(int year, int month, int day)
      : _utc = DateTime.utc(year, month, day) {
    if (_utc.year != year || _utc.month != month || _utc.day != day) {
      throw ArgumentError('Invalid date: $year-$month-$day');
    }
  }

  LocalDate._(this._utc);

  /// Takes the calendar date of [dateTime] in its own zone (local or UTC).
  factory LocalDate.fromDateTime(DateTime dateTime) =>
      LocalDate(dateTime.year, dateTime.month, dateTime.day);

  factory LocalDate.today() => LocalDate.fromDateTime(DateTime.now());

  /// Parses `yyyy-MM-dd`.
  factory LocalDate.parse(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) throw FormatException('Invalid LocalDate', value);
    return LocalDate(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  /// Midnight UTC of this date; used only for arithmetic, never displayed.
  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  /// ISO weekday: Monday = 1 … Sunday = 7.
  int get weekday => _utc.weekday;

  LocalDate addDays(int days) => LocalDate._(_utc.add(Duration(days: days)));

  /// Whole days from this date to [other] (positive if [other] is later).
  int daysUntil(LocalDate other) => other._utc.difference(_utc).inDays;

  /// Monday of the ISO week containing this date.
  LocalDate get startOfWeek => addDays(1 - weekday);

  /// Local midnight, for display and for building local DateTimes.
  DateTime toLocalDateTime() => DateTime(year, month, day);

  bool isBefore(LocalDate other) => compareTo(other) < 0;
  bool isAfter(LocalDate other) => compareTo(other) > 0;

  @override
  int compareTo(LocalDate other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is LocalDate && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';
}
