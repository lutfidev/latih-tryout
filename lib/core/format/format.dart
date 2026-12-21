import 'package:intl/intl.dart';

/// Format tanggal/waktu untuk UI. Server mengirim UTC; UI menampilkan WIB.
///
/// WIB = UTC+7 tanpa musim panas, jadi cukup digeser 7 jam. Panggil
/// `initializeDateFormatting('id')` sekali sebelum memakai fungsi ini.
abstract final class AppFormat {
  static const _wibOffset = Duration(hours: 7);
  static const _locale = 'id';

  static DateTime toWib(DateTime date) => date.toUtc().add(_wibOffset);

  /// "Selasa, 1 Desember 2026" (WIB).
  static String dateLongWib(DateTime date) =>
      DateFormat('EEEE, d MMMM y', _locale).format(toWib(date));

  /// "09.30 WIB".
  static String timeWib(DateTime date) =>
      '${DateFormat('HH.mm', _locale).format(toWib(date))} WIB';

  /// "1 Desember 2026" (WIB).
  static String dateWib(DateTime date) =>
      DateFormat('d MMMM y', _locale).format(toWib(date));

  /// Tanggal kalender tanpa zona ("2001-03-14") -> "14 Maret 2001".
  static String calendarDate(String isoDate) {
    final parts = isoDate.split('-').map(int.parse).toList();
    return DateFormat(
      'd MMMM y',
      _locale,
    ).format(DateTime(parts[0], parts[1], parts[2]));
  }

  /// "Rizky Pratama Nugroho" -> "RP".
  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts[0][0];
    final second = parts.length > 1 ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }

  /// 3.96 -> "3,96".
  static String decimal(num value, {int digits = 2}) =>
      NumberFormat('#,##0.${'#' * digits}', _locale).format(value);
}
