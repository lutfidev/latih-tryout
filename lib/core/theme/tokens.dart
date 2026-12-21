import 'package:flutter/painting.dart';

/// Design tokens dari artboard "Komponen" di Claude Design.
///
/// Nilainya sama persis dengan `@theme` di `resources/css/app.css` repo
/// latih-tryout-web. Widget memakai nama token ini, bukan hex langsung.
abstract final class AppColors {
  // Warna utama
  static const primary = Color(0xFF1E4E9C);
  static const primaryHover = Color(0xFF173E7D);
  static const primaryPressed = Color(0xFF12336A);
  static const header = Color(0xFF12366E);
  static const headerLine = Color(0xFF7F9CCB);
  static const headerInk2 = Color(0xFFD5E0F2);
  static const headerInk3 = Color(0xFFAFC3E3);
  static const headerDivider = Color(0xFF2F548F);
  static const headerControl = Color(0xFF4F72AD);
  static const danger = Color(0xFFC62828);
  static const selected = Color(0xFFEAF1FB);
  static const selectedInk = Color(0xFF12336A);
  static const hoverSurface = Color(0xFFF7F9FC);
  static const focusRing = Color(0xFF93B4E8);

  // Netral
  static const canvas = Color(0xFFF3F5F8);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFD8DEE8);
  static const lineSoft = Color(0xFFEEF1F5);
  static const lineStrong = Color(0xFFC9CED6);
  static const ink = Color(0xFF1F2937);
  static const ink2 = Color(0xFF5B6577);
  static const optionRing = Color(0xFF8C96A8);

  // Status nomor soal
  static const qEmpty = Color(0xFFE5E7EB);
  static const qEmptyInk = Color(0xFF374151);
  static const qAnswered = Color(0xFF15803D);
  static const qDoubtful = Color(0xFFF5B800);
  static const qDoubtfulInk = Color(0xFF3A2A00);
  static const qDoubtfulIcon = Color(0xFF8A6400);

  // Badge hasil
  static const successBg = Color(0xFFEAF6EE);
  static const successLine = Color(0xFFB9DFC6);
  static const successInk = Color(0xFF14532D);
  static const dangerBg = Color(0xFFFDECEC);
  static const dangerLine = Color(0xFFF3C1C1);
  static const dangerInk = Color(0xFF7F1D1D);
  static const dangerTint = Color(0xFFFFE3E3);
  static const infoLine = Color(0xFFC7D7F0);

  static const white = Color(0xFFFFFFFF);
}

/// Radius: 4px badge, 6px tombol & nomor soal, 8px kartu & pilihan jawaban.
abstract final class AppRadius {
  static const double sm = 4;
  static const double md = 6;
  static const double lg = 8;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
}

/// Grid 8px (dengan langkah setengah 4px seperti di design).
abstract final class AppSpace {
  static const double x0_5 = 4;
  static const double x1 = 8;
  static const double x1_5 = 12;
  static const double x2 = 16;
  static const double x2_5 = 20;
  static const double x3 = 24;
  static const double x4 = 32;
  static const double x5 = 40;
  static const double x6 = 48;
}

/// Bayangan hanya pada modal (`shadow-modal`).
abstract final class AppShadows {
  static const modal = [
    BoxShadow(
      color: Color(0x1F0F172A), // rgb(15 23 42 / 0.12)
      offset: Offset(0, 12),
      blurRadius: 32,
    ),
  ];
}

/// Titik henti lebar layar, sama dengan Tailwind di web (`md`, `lg`).
abstract final class AppBreakpoints {
  /// Tablet (artboard 834).
  static const double md = 768;

  /// Desktop.
  static const double lg = 1024;
}

/// Ukuran komponen tetap dari design.
abstract final class AppSizes {
  static const double buttonHeight = 44;
  static const double buttonHeightLg = 52;
  static const double inputHeight = 44;
  static const double questionNumber = 38;
  static const double questionNumberMobile = 44;
  static const double optionMinHeight = 52;
  static const double optionCircle = 30;
  static const double touchTarget = 44;
}
