import 'package:intl/intl.dart';

class Formatters {
  /// Formats a double as currency with "Rs" prefix and comma separation.
  /// Example: formatCurrency(45000) → "Rs 45,000"
  static String formatCurrency(double amount) {
    final formatter = NumberFormat('#,##0.00', 'en_US');
    return 'Rs ${formatter.format(amount)}';
  }

  /// Formats a DateTime as a readable date.
  /// Example: formatDate(DateTime(2026, 6, 1)) → "June 01, 2026"
  static String formatDate(DateTime date) {
    return DateFormat('MMMM dd, yyyy').format(date);
  }

  /// Formats a DateTime as month and year.
  /// Example: formatMonth(DateTime(2026, 6, 1)) → "June 2026"
  static String formatMonth(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }
}
