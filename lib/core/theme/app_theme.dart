import 'package:material_ui/material_ui.dart';

import 'app_text.dart';
import 'tokens.dart';

/// ThemeData dari design tokens. Komponen tampilan dibuat sendiri di
/// `lib/widgets`, jadi theme ini hanya mengatur font, warna dasar, dan
/// mematikan efek Material (ripple, tint) yang tidak ada di design.
ThemeData buildAppTheme() {
  const scheme = ColorScheme.light(
    primary: AppColors.primary,
    onPrimary: AppColors.white,
    secondary: AppColors.primary,
    onSecondary: AppColors.white,
    error: AppColors.danger,
    onError: AppColors.white,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    outline: AppColors.line,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: AppText.family,
    scaffoldBackgroundColor: AppColors.canvas,
    canvasColor: AppColors.canvas,
    dividerColor: AppColors.line,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    splashColor: Colors.transparent,
    hoverColor: Colors.transparent,
    focusColor: Colors.transparent,
    visualDensity: VisualDensity.standard,
    // Typography polos: tanpa line-height 1.43 dan letter-spacing bawaan
    // Material 3, supaya teks memakai line-height "normal" Inter seperti design.
    typography: Typography(
      englishLike: _plainTextTheme(null),
      dense: _plainTextTheme(null),
      tall: _plainTextTheme(null),
      black: _plainTextTheme(AppColors.ink),
      white: _plainTextTheme(AppColors.white),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.primary,
      selectionColor: AppColors.focusRing,
      selectionHandleColor: AppColors.primary,
    ),
    scrollbarTheme: const ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(AppColors.lineStrong),
    ),
  );
}

TextTheme _plainTextTheme(Color? color) {
  final style = TextStyle(
    fontFamily: AppText.family,
    color: color,
    fontSize: 16,
    textBaseline: TextBaseline.alphabetic,
  );
  return TextTheme(
    displayLarge: style,
    displayMedium: style,
    displaySmall: style,
    headlineLarge: style,
    headlineMedium: style,
    headlineSmall: style,
    titleLarge: style,
    titleMedium: style,
    titleSmall: style,
    bodyLarge: style,
    bodyMedium: style,
    bodySmall: style,
    labelLarge: style,
    labelMedium: style,
    labelSmall: style,
  );
}
