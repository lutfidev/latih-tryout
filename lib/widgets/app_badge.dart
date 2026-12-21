import 'package:flutter/widgets.dart';

import '../core/theme/app_text.dart';
import '../core/theme/tokens.dart';

enum AppBadgeTone { subtest, success, danger, neutral, info, outline }

/// Badge radius 4px, 13/600 (artboard Komponen).
class AppBadge extends StatelessWidget {
  const AppBadge(
    this.label, {
    super.key,
    this.tone = AppBadgeTone.subtest,
    this.fontSize = 13,
  });

  final String label;
  final AppBadgeTone tone;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (tone) {
      AppBadgeTone.subtest => (AppColors.selected, AppColors.primary, null),
      AppBadgeTone.success => (
        AppColors.successBg,
        AppColors.successInk,
        AppColors.successLine,
      ),
      AppBadgeTone.danger => (
        AppColors.dangerBg,
        AppColors.dangerInk,
        AppColors.dangerLine,
      ),
      AppBadgeTone.neutral => (
        AppColors.canvas,
        AppColors.qEmptyInk,
        AppColors.line,
      ),
      AppBadgeTone.info => (
        AppColors.selected,
        AppColors.selectedInk,
        AppColors.infoLine,
      ),
      AppBadgeTone.outline => (
        AppColors.surface,
        AppColors.ink,
        AppColors.line,
      ),
    };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 10,
        vertical: border == null ? 4 : 3,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.smAll,
        border: border == null ? null : Border.all(color: border),
      ),
      child: Text(
        label,
        style: AppText.sized(fontSize, weight: FontWeight.w600, color: fg),
      ),
    );
  }
}

/// Penanda "SIMULASI" di header. [dark] untuk header biru tua.
class SimulationTag extends StatelessWidget {
  const SimulationTag({super.key, this.dark = false});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dark ? 5 : 6, vertical: 2),
      decoration: BoxDecoration(
        color: dark ? null : AppColors.selected,
        borderRadius: AppRadius.smAll,
        border: Border.all(
          color: dark ? AppColors.headerLine : AppColors.infoLine,
        ),
      ),
      child: Text(
        'SIMULASI',
        style: AppText.sized(
          dark ? 10 : 11,
          weight: FontWeight.w600,
          color: dark ? AppColors.headerInk2 : AppColors.selectedInk,
        ),
      ),
    );
  }
}
