import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import '../../core/theme/app_text.dart';
import '../../core/theme/tokens.dart';
import '../../widgets/app_card.dart';
import '../../widgets/layout/responsive.dart';
import '../../widgets/layout/site_header.dart';

/// Kerangka Masuk/Daftar. Tidak ada artboard khusus: memakai header
/// Landing dan kartu standar, sama seperti web.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tablet = context.isTablet;
    return Scaffold(
      body: Column(
        children: [
          SiteHeader(
            onHome: () => context.go('/'),
            onStart: () => context.go('/persiapan'),
          ),
          Expanded(
            child: PageScroll(
              footer: const SiteFooter(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: tablet ? 64 : 32,
                ),
                child: MaxWidth(
                  maxWidth: 440,
                  child: AppCard(
                    padding: EdgeInsets.all(tablet ? 32 : 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: tablet
                                ? AppText.title
                                : AppText.sized(24, weight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subtitle,
                          style: AppText.paragraph(15).copyWith(height: 1.55),
                        ),
                        const SizedBox(height: 24),
                        child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Belum punya akun? Daftar" / "Sudah punya akun? Masuk".
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        Text('$question ', style: AppText.sized(15, color: AppColors.ink2)),
        _Link(label: action, onTap: onTap),
      ],
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Semantics(
        link: true,
        child: Text(
          label,
          style: AppText.sized(
            15,
            weight: FontWeight.w600,
          ).copyWith(color: AppColors.primary),
        ),
      ),
    );
  }
}
