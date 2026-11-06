/// Immutable (year, month) pair used as a key for monthly grouping and
/// navigation between months.
class MonthPeriod implements Comparable<MonthPeriod> {
  final int year;

  /// 1-based month (1 = January ... 12 = December).
  final int month;

  const MonthPeriod(this.year, this.month);

  factory MonthPeriod.fromDate(DateTime date) =>
      MonthPeriod(date.year, date.month);

  factory MonthPeriod.current() => MonthPeriod.fromDate(DateTime.now());

  DateTime get firstDay => DateTime(year, month, 1);

  DateTime get lastDay => DateTime(year, month + 1, 0);

  int get daysInMonth => lastDay.day;

  /// Stable string key, e.g. "2026-11".
  String get key => '$year-${month.toString().padLeft(2, '0')}';

  MonthPeriod get previous =>
      month == 1 ? MonthPeriod(year - 1, 12) : MonthPeriod(year, month - 1);

  MonthPeriod get next =>
      month == 12 ? MonthPeriod(year + 1, 1) : MonthPeriod(year, month + 1);

  bool get isCurrentMonth {
    final now = DateTime.now();
    return year == now.year && month == now.month;
  }

  @override
  int compareTo(MonthPeriod other) {
    if (year != other.year) return year.compareTo(other.year);
    return month.compareTo(other.month);
  }

  @override
  bool operator ==(Object other) =>
      other is MonthPeriod && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => key;
}
