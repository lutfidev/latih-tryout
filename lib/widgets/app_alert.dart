import 'package:flutter/widgets.dart';

import '../core/theme/app_text.dart';
import '../core/theme/tokens.dart';
import 'app_icons.dart';

enum AppAlertTone { info, danger }

/// Kotak keterangan. `info`: latar canvas + ikon info. `danger`: pesan error.
class AppAlert extends StatelessWidget {
  const AppAlert({
    super.key,
    required this.child,
    this.tone = AppAlertTone.info,
  });

  /// Teks biasa: pakai [AppAlert.text].
  final Widget child;
  final AppAlertTone tone;

  factory AppAlert.text(
    String text, {
    Key? key,
    AppAlertTone tone = AppAlertTone.info,
  }) => AppAlert(key: key, tone: tone, child: Text(text));

  @override
  Widget build(BuildContext context) {
    final danger = tone == AppAlertTone.danger;
    return Semantics(
      liveRegion: danger,
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: danger ? AppColors.dangerBg : AppColors.canvas,
          borderRadius: AppRadius.mdAll,
          border: Border.all(
            color: danger ? AppColors.dangerLine : AppColors.line,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: AppIconView(
                AppIcon.info,
                color: danger ? AppColors.danger : AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DefaultTextStyle.merge(
                style: AppText.sized(
                  14,
                  height: 1.55,
                  color: danger ? AppColors.dangerInk : AppColors.ink2,
                ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Status Memenuhi / Tidak Memenuhi Nilai Ambang Batas (ikon + teks).
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.passed,
    required this.title,
    this.detail,
  });

  final bool passed;
  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final ink = passed ? AppColors.successInk : AppColors.dangerInk;
    // Border kiri 4px berwarna + border tipis: digambar sebagai strip di
    // atas border seragam (Flutter tidak mendukung border beda warna + radius).
    return ClipRRect(
      borderRadius: AppRadius.mdAll,
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(17, 12, 14, 12),
            decoration: BoxDecoration(
              color: passed ? AppColors.successBg : AppColors.dangerBg,
              borderRadius: AppRadius.mdAll,
              border: Border.all(
                color: passed ? AppColors.successLine : AppColors.dangerLine,
              ),
            ),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                AppIconView(
                  passed ? AppIcon.check : AppIcon.close,
                  strokeWidth: 3,
                  color: passed ? AppColors.qAnswered : AppColors.danger,
                ),
                Text(
                  title,
                  style: AppText.sized(15, weight: FontWeight.w700, color: ink),
                ),
                if (detail != null)
                  Text(detail!, style: AppText.sized(13, color: ink)),
              ],
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 4,
            child: ColoredBox(
              color: passed ? AppColors.qAnswered : AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }
}
