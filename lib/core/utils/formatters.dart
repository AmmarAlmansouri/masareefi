import 'package:intl/intl.dart';
import 'package:masareefi/core/constants/app_constants.dart';

/// Central place for number / date / currency formatting (Arabic locale aware).
class Formatters {
  Formatters._();

  static final NumberFormat _number = NumberFormat('#,##0.##');

  /// "1,234.56"
  static String amount(num value) => _number.format(value);

  /// "1,234.56 ر.ي" or "$1,234.56"
  static String currency(num value, String currencyCode) {
    final c = Currency.fromCode(currencyCode);
    final n = _number.format(value);
    return c.code == 'USD' ? '${c.symbol}$n' : '$n ${c.symbol}';
  }

  /// "نوفمبر 2026"
  static String monthYear(DateTime date) =>
      DateFormat('MMMM yyyy', 'ar').format(date);

  /// "12 نوفمبر 2026"
  static String shortDate(DateTime date) =>
      DateFormat('d MMMM yyyy', 'ar').format(date);

  /// "الخميس، 12 نوفمبر 2026"
  static String fullDate(DateTime date) =>
      DateFormat('EEEE، d MMMM yyyy', 'ar').format(date);

  /// "03:45 م"
  static String time(DateTime date) => DateFormat('hh:mm a', 'ar').format(date);

  /// "12 نوفمبر، 03:45 م"
  static String dateTime(DateTime date) => '${shortDate(date)}، ${time(date)}';
}
