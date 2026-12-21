import 'package:flutter/widgets.dart';

import '../../core/theme/app_text.dart';
import '../../core/theme/tokens.dart';
import '../app_badge.dart';
import '../app_button.dart';
import '../app_icons.dart';
import '../pressable.dart';
import 'responsive.dart';

/// Tautan section di menu Landing.
class HeaderLink {
  const HeaderLink(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;
}

/// Logo "SK" + nama aplikasi.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Simulasi CAT SKD, ke beranda',
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: AppRadius.mdAll,
            ),
            child: Text(
              'SK',
              style: AppText.sized(
                13,
                weight: FontWeight.w700,
                color: AppColors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              'Simulasi CAT SKD',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.sized(15, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Header putih Landing (dan Masuk/Daftar): tinggi 60px, tombol menu 44px.
/// Menu berisi tautan section, Masuk/Keluar, dan "Mulai Simulasi".
class SiteHeader extends StatefulWidget {
  const SiteHeader({
    super.key,
    required this.onHome,
    required this.onStart,
    this.links = const [],
    this.authLabel,
    this.onAuth,
  });

  final VoidCallback onHome;
  final VoidCallback onStart;
  final List<HeaderLink> links;

  /// "Masuk" atau "Keluar"; null saat status masuk belum diketahui.
  final String? authLabel;
  final VoidCallback? onAuth;

  @override
  State<SiteHeader> createState() => _SiteHeaderState();
}

class _SiteHeaderState extends State<SiteHeader> {
  bool _open = false;

  void _close(VoidCallback action) {
    setState(() => _open = false);
    action();
  }

  @override
  Widget build(BuildContext context) {
    final pad = context.pagePadding;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 60,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: pad),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(child: AppLogo(onTap: widget.onHome)),
                          const SizedBox(width: 10),
                          const SimulationTag(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _MenuButton(
                      open: _open,
                      onTap: () => setState(() => _open = !_open),
                    ),
                  ],
                ),
              ),
            ),
            if (_open)
              Container(
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 16),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.line)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final link in widget.links)
                      _MenuItem(
                        label: link.label,
                        onTap: () => _close(link.onTap),
                      ),
                    if (widget.authLabel != null && widget.onAuth != null)
                      _MenuItem(
                        label: widget.authLabel!,
                        onTap: () => _close(widget.onAuth!),
                      ),
                    const SizedBox(height: 8),
                    AppButton(
                      label: 'Mulai Simulasi',
                      fullWidth: true,
                      onPressed: () => _close(widget.onStart),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.open, required this.onTap});

  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: open ? 'Tutup menu' : 'Buka menu',
      builder: (context, state) => Container(
        width: AppSizes.touchTarget,
        height: AppSizes.touchTarget,
        decoration: BoxDecoration(
          color: state.hovered ? AppColors.hoverSurface : AppColors.surface,
          borderRadius: AppRadius.mdAll,
          border: Border.all(color: AppColors.line),
          boxShadow: state.focused
              ? const [BoxShadow(color: AppColors.focusRing, spreadRadius: 2)]
              : null,
        ),
        child: Center(
          child: AppIconView(
            open ? AppIcon.close : AppIcon.menu,
            size: 20,
            color: AppColors.ink,
          ),
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, state) => Container(
        constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: AppText.sized(
            16,
            color: state.hovered ? AppColors.primary : AppColors.ink,
          ),
        ),
      ),
    );
  }
}

/// Footer Landing: dua baris 13px `ink-2`.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final style = AppText.sized(13, color: AppColors.ink2, height: 1.5);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.pagePadding,
        vertical: 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Simulasi, tidak berafiliasi dengan instansi pemerintah.',
            style: style,
          ),
          const SizedBox(height: 6),
          Text(
            '© ${DateTime.now().year} Simulasi CAT SKD · Platform latihan independen',
            style: style,
          ),
        ],
      ),
    );
  }
}
