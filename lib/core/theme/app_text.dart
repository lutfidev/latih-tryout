import 'package:flutter/painting.dart';

import 'tokens.dart';

/// Tipografi dari artboard Komponen. Font Inter di-bundle di `assets/fonts`.
///
/// Line-height bawaan `null` (= "normal" milik font, seperti design);
/// paragraf memakai [AppText.paragraph] dengan 1.6 eksplisit.
abstract final class AppText {
  static const String family = 'Inter';

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static const TextStyle base = TextStyle(
    fontFamily: family,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  /// Judul layar 28/700.
  static const TextStyle title = TextStyle(
    fontFamily: family,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  /// Teks soal 18/1.6.
  static const TextStyle question = TextStyle(
    fontFamily: family,
    fontSize: 18,
    height: 1.6,
    color: AppColors.ink,
  );

  /// Teks pilihan jawaban 16.
  static const TextStyle option = TextStyle(
    fontFamily: family,
    fontSize: 16,
    color: AppColors.ink,
  );

  /// Nomor soal 14/600 tabular.
  static const TextStyle number = TextStyle(
    fontFamily: family,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    fontFeatures: tabular,
  );

  /// Timer 24/700 tabular.
  static const TextStyle timer = TextStyle(
    fontFamily: family,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    fontFeatures: tabular,
  );

  /// Label section 13/600 uppercase `ink-2` (teks di-uppercase oleh widget).
  static const TextStyle sectionLabel = TextStyle(
    fontFamily: family,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    color: AppColors.ink2,
  );

  /// Teks tombol 15/600.
  static const TextStyle button = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  /// Paragraf dengan line-height 1.6.
  static TextStyle paragraph(double size, {Color color = AppColors.ink2}) =>
      TextStyle(fontFamily: family, fontSize: size, height: 1.6, color: color);

  /// Teks ukuran bebas dengan line-height normal.
  static TextStyle sized(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double? height,
    double? letterSpacing,
    bool tabularFigures = false,
  }) => TextStyle(
    fontFamily: family,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    fontFeatures: tabularFigures ? tabular : null,
  );
}
