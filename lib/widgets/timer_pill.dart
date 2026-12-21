import 'package:flutter/widgets.dart';

import '../core/theme/app_text.dart';
import '../core/theme/tokens.dart';
import 'app_icons.dart';

/// Kapsul timer di header `header`: putih, berubah `danger` saat sisa waktu
/// di bawah `warning_seconds` (dari aturan sesi, bukan angka tetap).
class TimerPill extends StatelessWidget {
  const TimerPill({
    super.key,
    required this.remainingSeconds,
    required this.warningSeconds,
  });

  final int remainingSeconds;
  final int warningSeconds;

  static String format(int seconds) {
    final s = seconds < 0 ? 0 : seconds;
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(sec)}' : '${two(m)}:${two(sec)}';
  }

  @override
  Widget build(BuildContext context) {
    final warning = remainingSeconds < warningSeconds;
    final fg = warning ? AppColors.white : AppColors.selectedInk;
    return Semantics(
      label: 'Sisa waktu ${format(remainingSeconds)}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: warning ? AppColors.danger : AppColors.surface,
          borderRadius: AppRadius.mdAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIconView(AppIcon.clock, color: fg),
            const SizedBox(width: 8),
            Text(
              format(remainingSeconds),
              style: AppText.timer.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
