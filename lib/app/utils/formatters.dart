import 'package:intl/intl.dart';

/// Formatting helpers for Indonesian Rupiah (integer-only) and Indonesian dates.
class AppFormatters {
  AppFormatters._();

  static final NumberFormat _idrFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  static final NumberFormat _compactNumber = NumberFormat('#,###', 'id_ID');

  /// Formats an integer Rupiah amount, e.g., 2500000 -> "Rp2.500.000".
  static String formatRupiah(int amount) {
    final isNegative = amount < 0;
    final formatted = _idrFormatter.format(amount.abs());
    return isNegative ? '-$formatted' : formatted;
  }

  /// Formats a signed Rupiah amount for transaction lists, e.g., "+Rp150.000".
  static String formatSignedRupiah(int amount, {required bool isIncome}) {
    final prefix = isIncome ? '+' : '-';
    return '$prefix${formatRupiah(amount.abs())}';
  }

  /// Formats an integer without currency symbol, e.g., 2500000 -> "2.500.000".
  static String formatPlainNumber(int amount) {
    return _compactNumber.format(amount);
  }

  /// Parses digits-only input string into integer Rupiah. Returns 0 if invalid.
  static int parseRupiahInput(String raw) {
    final digitsOnly = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return 0;
    return int.tryParse(digitsOnly) ?? 0;
  }

  /// Formats date as "9 Des 2026".
  static String formatShortDate(DateTime date) {
    return DateFormat('d MMM yyyy', 'id_ID').format(date);
  }

  /// Formats date as "Rabu, 9 Desember 2026".
  static String formatFullDate(DateTime date) {
    return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
  }

  /// Formats month & year as "Desember 2026".
  static String formatMonthYear(DateTime date) {
    return DateFormat('MMMM yyyy', 'id_ID').format(date);
  }

  /// Formats time as "08:00".
  static String formatTime(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
