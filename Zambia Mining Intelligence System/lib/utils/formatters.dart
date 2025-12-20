import 'package:intl/intl.dart';

/// Formatters
/// Data formatting utilities for consistent display
class Formatters {
  // ============ Currency Formatting ============

  /// Format currency with symbol
  static String currency(
    double amount, {
    String symbol = '\$',
    int decimals = 2,
    String locale = 'en_US',
  }) {
    final formatter = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: decimals,
      locale: locale,
    );
    return formatter.format(amount);
  }

  /// Format currency in USD
  static String usd(double amount) {
    return currency(amount, symbol: '\$');
  }

  /// Format currency in ZMW (Zambian Kwacha)
  static String zmw(double amount) {
    return currency(amount, symbol: 'ZMW ');
  }

  // ============ Number Formatting ============

  /// Format number with commas
  static String number(num value, {int decimals = 0}) {
    final pattern = decimals > 0 ? '#,##0.${'0' * decimals}' : '#,##0';
    final formatter = NumberFormat(pattern);
    return formatter.format(value);
  }

  /// Format percentage
  static String percentage(double value, {int decimals = 2}) {
    return '${(value * 100).toStringAsFixed(decimals)}%';
  }

  /// Format compact number (1.2K, 3.4M, etc.)
  static String compactNumber(num value) {
    final formatter = NumberFormat.compact();
    return formatter.format(value);
  }

  /// Format compact currency
  static String compactCurrency(double value, {String symbol = '\$'}) {
    final formatter = NumberFormat.compactCurrency(symbol: symbol);
    return formatter.format(value);
  }

  // ============ Date & Time Formatting ============

  /// Format date (yyyy-MM-dd)
  static String date(DateTime date, {String format = 'yyyy-MM-dd'}) {
    return DateFormat(format).format(date);
  }

  /// Format date for display (MMM dd, yyyy)
  static String dateDisplay(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  /// Format date and time
  static String dateTime(DateTime dateTime) {
    return DateFormat('MMM dd, yyyy HH:mm').format(dateTime);
  }

  /// Format time only (HH:mm)
  static String time(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }

  /// Format time with seconds
  static String timeWithSeconds(DateTime dateTime) {
    return DateFormat('HH:mm:ss').format(dateTime);
  }

  /// Format relative time (e.g., "2 hours ago", "yesterday")
  static String relativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return years == 1 ? '1 year ago' : '$years years ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return months == 1 ? '1 month ago' : '$months months ago';
    } else if (difference.inDays > 0) {
      return difference.inDays == 1 ? 'yesterday' : '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return difference.inHours == 1 ? '1 hour ago' : '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return difference.inMinutes == 1 ? '1 minute ago' : '${difference.inMinutes} minutes ago';
    } else {
      return 'just now';
    }
  }

  // ============ Mining-Specific Formatting ============

  /// Format mining unit with quantity
  static String miningUnit(double quantity, String unit) {
    return '${number(quantity, decimals: 2)} $unit';
  }

  /// Format quantity in metric tons
  static String metricTons(double quantity) {
    return miningUnit(quantity, 'MT');
  }

  /// Format quantity in kilograms
  static String kilograms(double quantity) {
    return miningUnit(quantity, 'kg');
  }

  /// Format royalty calculation
  static String royalty(double totalValue, {double rate = 0.06}) {
    final royaltyAmount = totalValue * rate;
    return '${currency(royaltyAmount)} (${percentage(rate)} of ${currency(totalValue)})';
  }

  // ============ Text Formatting ============

  /// Capitalize first letter of string
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return '${text[0].toUpperCase()}${text.substring(1).toLowerCase()}';
  }

  /// Capitalize first letter of each word
  static String capitalizeWords(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) => capitalize(word)).join(' ');
  }

  /// Truncate text with ellipsis
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  // ============ File Size Formatting ============

  /// Format file size (bytes to KB, MB, GB)
  static String fileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }

  // ============ Validation Formatting ============

  /// Format phone number (add spaces)
  static String phoneNumber(String phone) {
    // Remove all non-digit characters
    final digits = phone.replaceAll(RegExp(r'\D'), '');

    // Format as +260 XX XXX XXXX for Zambian numbers
    if (digits.startsWith('260') && digits.length == 12) {
      return '+${digits.substring(0, 3)} ${digits.substring(3, 5)} ${digits.substring(5, 8)} ${digits.substring(8)}';
    }

    // Default formatting
    return phone;
  }

  // ============ Confidence Score Formatting ============

  /// Format confidence score as percentage with color indication
  static String confidence(double score) {
    return '${(score * 100).toStringAsFixed(2)}%';
  }

  // ============ Risk Level Formatting ============

  /// Format risk level with percentage
  static String riskLevel(String level, double probability) {
    return '$level (${percentage(probability)})';
  }
}
