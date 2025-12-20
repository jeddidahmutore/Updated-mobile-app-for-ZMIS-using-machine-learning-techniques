import 'package:intl/intl.dart';

/// Dart Extensions
/// Convenience extensions for common operations

// ============ String Extensions ============
extension StringExtensions on String {
  /// Capitalize first letter
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalize each word
  String capitalizeWords() {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize()).join(' ');
  }

  /// Check if string is valid email
  bool get isValidEmail {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(this);
  }

  /// Check if string is numeric
  bool get isNumeric {
    return double.tryParse(this) != null;
  }

  /// Check if string is integer
  bool get isInteger {
    return int.tryParse(this) != null;
  }

  /// Convert string to title case
  String toTitleCase() {
    return split(' ')
        .map((word) => word.isEmpty
            ? ''
            : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');
  }

  /// Truncate string with ellipsis
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}...';
  }

  /// Remove all whitespace
  String removeWhitespace() {
    return replaceAll(RegExp(r'\s+'), '');
  }

  /// Convert to kebab-case
  String toKebabCase() {
    return toLowerCase().replaceAll(RegExp(r'\s+'), '-');
  }

  /// Convert to snake_case
  String toSnakeCase() {
    return toLowerCase().replaceAll(RegExp(r'\s+'), '_');
  }

  /// Parse to DateTime or return null
  DateTime? toDateTime() {
    try {
      return DateTime.parse(this);
    } catch (e) {
      return null;
    }
  }

  /// Parse to double or return null
  double? toDoubleOrNull() {
    return double.tryParse(this);
  }

  /// Parse to int or return null
  int? toIntOrNull() {
    return int.tryParse(this);
  }
}

// ============ DateTime Extensions ============
extension DateTimeExtensions on DateTime {
  /// Format to string (yyyy-MM-dd)
  String toDateString() {
    return DateFormat('yyyy-MM-dd').format(this);
  }

  /// Format to display string (MMM dd, yyyy)
  String toDisplayString() {
    return DateFormat('MMM dd, yyyy').format(this);
  }

  /// Format to date and time string
  String toDateTimeString() {
    return DateFormat('MMM dd, yyyy HH:mm').format(this);
  }

  /// Check if same day as another date
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// Get start of day (00:00:00)
  DateTime get startOfDay {
    return DateTime(year, month, day);
  }

  /// Get end of day (23:59:59)
  DateTime get endOfDay {
    return DateTime(year, month, day, 23, 59, 59);
  }

  /// Check if today
  bool get isToday {
    final now = DateTime.now();
    return isSameDay(now);
  }

  /// Check if yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameDay(yesterday);
  }

  /// Check if tomorrow
  bool get isTomorrow {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return isSameDay(tomorrow);
  }

  /// Check if in the past
  bool get isPast {
    return isBefore(DateTime.now());
  }

  /// Check if in the future
  bool get isFuture {
    return isAfter(DateTime.now());
  }

  /// Get days ago
  int get daysAgo {
    final now = DateTime.now();
    return now.difference(this).inDays;
  }

  /// Get hours ago
  int get hoursAgo {
    final now = DateTime.now();
    return now.difference(this).inHours;
  }

  /// Add months
  DateTime addMonths(int months) {
    return DateTime(year, month + months, day, hour, minute, second);
  }

  /// Add years
  DateTime addYears(int years) {
    return DateTime(year + years, month, day, hour, minute, second);
  }
}

// ============ Double Extensions ============
extension DoubleExtensions on double {
  /// Format to currency string
  String toCurrency({String symbol = '\$', int decimals = 2}) {
    final formatter = NumberFormat.currency(symbol: symbol, decimalDigits: decimals);
    return formatter.format(this);
  }

  /// Format to percentage string
  String toPercentage({int decimals = 2}) {
    return '${(this * 100).toStringAsFixed(decimals)}%';
  }

  /// Format with commas
  String toCommaString({int decimals = 2}) {
    final formatter = NumberFormat('#,##0.${'0' * decimals}');
    return formatter.format(this);
  }

  /// Round to decimal places
  double roundToDecimal(int places) {
    final mod = pow(10.0, places).toDouble();
    return ((this * mod).round().toDouble() / mod);
  }

  /// Check if value is between min and max
  bool isBetween(double min, double max) {
    return this >= min && this <= max;
  }
}

// ============ Int Extensions ============
extension IntExtensions on int {
  /// Format with commas
  String toCommaString() {
    final formatter = NumberFormat('#,##0');
    return formatter.format(this);
  }

  /// Format to compact string (1K, 1M, etc.)
  String toCompactString() {
    final formatter = NumberFormat.compact();
    return formatter.format(this);
  }

  /// Check if value is between min and max
  bool isBetween(int min, int max) {
    return this >= min && this <= max;
  }

  /// Convert to ordinal string (1st, 2nd, 3rd, etc.)
  String toOrdinal() {
    if (this % 100 >= 11 && this % 100 <= 13) {
      return '${this}th';
    }
    switch (this % 10) {
      case 1:
        return '${this}st';
      case 2:
        return '${this}nd';
      case 3:
        return '${this}rd';
      default:
        return '${this}th';
    }
  }
}

// ============ List Extensions ============
extension ListExtensions<T> on List<T> {
  /// Check if list is null or empty
  bool get isNullOrEmpty {
    return isEmpty;
  }

  /// Check if list is not null or empty
  bool get isNotNullOrEmpty {
    return isNotEmpty;
  }

  /// Get first element or null
  T? get firstOrNull {
    return isEmpty ? null : first;
  }

  /// Get last element or null
  T? get lastOrNull {
    return isEmpty ? null : last;
  }

  /// Chunk list into smaller lists
  List<List<T>> chunk(int size) {
    final chunks = <List<T>>[];
    for (var i = 0; i < length; i += size) {
      final end = (i + size < length) ? i + size : length;
      chunks.add(sublist(i, end));
    }
    return chunks;
  }
}

// ============ Helper Functions ============

/// Calculate power (for rounding)
num pow(num x, num exponent) {
  var result = 1.0;
  for (var i = 0; i < exponent; i++) {
    result *= x;
  }
  return result;
}
