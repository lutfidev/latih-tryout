import 'package:flutter/widgets.dart';

import '../../core/format/format.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/tokens.dart';
import '../app_badge.dart';
import '../pressable.dart';
import 'responsive.dart';

/// Header biru tua (`header`) untuk Persiapan dan layar ujian: 56px,
/// "SIMULASI CAT SKD" + tag SIMULASI, inisial peserta (nama di tablet).
class ExamHeader extends StatelessWidget {
  const ExamHeader({
    super.key,
    required this.userName,
    this.onHome,
    this.trailing,
  });

  final String userName;
  final VoidCallback? onHome;

  /// Kontrol tambahan di kanan, sebelum inisial (contoh tombol Keluar).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tablet = context.isTablet;
    return ColoredBox(
      color: AppColors.header,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: context.pagePadding),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Pressable(
                          onTap: onHome,
                          semanticLabel: 'Simulasi CAT SKD, ke beranda',
                          builder: (context, _) => Text(
                            'SIMULASI CAT SKD',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.sized(
                              15,
                              weight: FontWeight.w700,
                              color: AppColors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const SimulationTag(dark: true),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (trailing != null) ...[trailing!, const SizedBox(width: 12)],
                Semantics(
                  label: userName,
                  excludeSemantics: true,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          AppFormat.initials(userName),
                          style: AppText.sized(
                            12,
                            weight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      if (tablet) ...[
                        const SizedBox(width: 12),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 240),
                          child: Text(
                            userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.sized(14, color: AppColors.white),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Footer halaman ujian: satu baris rata tengah.
class ExamFooter extends StatelessWidget {
  const ExamFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.pagePadding,
        vertical: 16,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Text(
        'Simulasi, tidak berafiliasi dengan instansi pemerintah.',
        textAlign: TextAlign.center,
        style: AppText.sized(13, color: AppColors.ink2, height: 1.5),
      ),
    );
  }
}
