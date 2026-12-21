import 'package:flutter/widgets.dart';

import '../core/theme/app_text.dart';
import '../core/theme/tokens.dart';
import 'app_icons.dart';
import 'pressable.dart';

enum AppButtonVariant {
  /// Biru `primary` (hover `primary-hover`, pressed `primary-pressed`).
  primary,

  /// Putih, border `line`, teks `primary`.
  secondary,

  /// `danger` (Selesai Ujian).
  danger,

  /// Putih dengan teks `selected-ink`, untuk di atas latar `header`.
  inverse,
}

enum AppButtonSize {
  /// 44px, 15/600.
  md,

  /// 52px, 16/600 (tombol utama layar mobile).
  lg,
}

/// Tombol dari artboard Komponen: tinggi 44px, padding 20px, radius 6px.
/// `onPressed == null` = varian nonaktif (`line` + `ink-2`).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.fullWidth = false,
    this.loading = false,
    this.trailingIcon,
    this.leadingIcon,
    this.height,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool fullWidth;
  final bool loading;
  final AppIcon? trailingIcon;
  final AppIcon? leadingIcon;

  /// Tinggi khusus bila design memakai ukuran lain (contoh 48 atau 50px).
  final double? height;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Pressable(
      onTap: enabled ? onPressed : null,
      semanticLabel: label,
      builder: (context, state) {
        final colors = _colors(state, enabled);
        final textStyle =
            (size == AppButtonSize.lg
                    ? AppText.button.copyWith(fontSize: 16)
                    : AppText.button)
                .copyWith(color: colors.foreground);
        final children = <Widget>[
          if (loading) ...[
            _Spinner(color: colors.foreground),
            const SizedBox(width: 10),
          ] else if (leadingIcon != null) ...[
            AppIconView(leadingIcon!, color: colors.foreground),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              label,
              style: textStyle,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailingIcon != null && !loading) ...[
            const SizedBox(width: 10),
            AppIconView(trailingIcon!, color: colors.foreground),
          ],
        ];
        return Container(
          decoration: focusRingDecoration(state.focused, AppRadius.mdAll),
          child: Container(
            height:
                height ??
                (size == AppButtonSize.lg
                    ? AppSizes.buttonHeightLg
                    : AppSizes.buttonHeight),
            width: fullWidth ? double.infinity : null,
            padding: EdgeInsets.symmetric(
              horizontal: size == AppButtonSize.lg ? 24 : 20,
            ),
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: AppRadius.mdAll,
              border: colors.border == null
                  ? null
                  : Border.all(color: colors.border!),
            ),
            child: Row(
              mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: children,
            ),
          ),
        );
      },
    );
  }

  ({Color background, Color foreground, Color? border}) _colors(
    PressState s,
    bool enabled,
  ) {
    if (!enabled && !loading) {
      return (
        background: AppColors.line,
        foreground: AppColors.ink2,
        border: null,
      );
    }
    switch (variant) {
      case AppButtonVariant.primary:
        return (
          background: s.pressed
              ? AppColors.primaryPressed
              : s.hovered
              ? AppColors.primaryHover
              : AppColors.primary,
          foreground: AppColors.white,
          border: null,
        );
      case AppButtonVariant.secondary:
        return (
          background: s.pressed || s.hovered
              ? AppColors.hoverSurface
              : AppColors.surface,
          foreground: AppColors.primary,
          border: AppColors.line,
        );
      case AppButtonVariant.danger:
        return (
          background: s.pressed || s.hovered
              ? const Color(0xFFA82222)
              : AppColors.danger,
          foreground: AppColors.white,
          border: null,
        );
      case AppButtonVariant.inverse:
        return (
          background: s.pressed || s.hovered
              ? AppColors.selected
              : AppColors.surface,
          foreground: AppColors.selectedInk,
          border: null,
        );
    }
  }
}

/// Tombol Ragu-ragu: border `q-doubtful`, terisi saat aktif, ikon bendera.
class DoubtfulButton extends StatelessWidget {
  const DoubtfulButton({
    super.key,
    required this.active,
    required this.onPressed,
    this.label = 'Ragu-ragu',
  });

  final bool active;
  final VoidCallback? onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      semanticLabel: label,
      selected: active,
      builder: (context, state) => Container(
        decoration: focusRingDecoration(state.focused, AppRadius.mdAll),
        child: Container(
          height: AppSizes.buttonHeight,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: active
                ? AppColors.qDoubtful
                : state.hovered
                ? const Color(0xFFFFF8E1)
                : AppColors.surface,
            borderRadius: AppRadius.mdAll,
            border: Border.all(color: AppColors.qDoubtful),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconView(
                active ? AppIcon.flagFilled : AppIcon.flag,
                size: 16,
                strokeWidth: active ? 2 : 2.2,
                color: active
                    ? AppColors.qDoubtfulInk
                    : AppColors.qDoubtfulIcon,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppText.button.copyWith(
                  color: AppColors.qDoubtfulInk,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tautan teks `primary` (hover `primary-hover`), target sentuh ≥ 44px.
class AppTextLink extends StatelessWidget {
  const AppTextLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.style,
    this.color = AppColors.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final TextStyle? style;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPressed,
      semanticLabel: label,
      builder: (context, state) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
        child: Align(
          widthFactor: 1,
          child: Container(
            decoration: focusRingDecoration(state.focused, AppRadius.smAll),
            child: Text(
              label,
              style: (style ?? AppText.sized(14, weight: FontWeight.w500))
                  .copyWith(
                    color: state.hovered || state.pressed
                        ? AppColors.primaryHover
                        : color,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Spinner extends StatefulWidget {
  const _Spinner({required this.color});

  final Color color;

  @override
  State<_Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<_Spinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _c,
    child: SizedBox.square(
      dimension: 16,
      child: CustomPaint(painter: _ArcPainter(widget.color)),
    ),
  );
}

class _ArcPainter extends CustomPainter {
  _ArcPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Offset.zero & size, 0, 4.4, false, paint);
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.color != color;
}
