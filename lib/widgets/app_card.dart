import 'package:flutter/widgets.dart';

import '../core/theme/app_text.dart';
import '../core/theme/tokens.dart';

/// Kartu putih: border `line`, radius 8px, tanpa bayangan.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.color = AppColors.surface,
    this.clip = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.line),
      ),
      padding: padding,
      child: child,
    );
  }
}

/// Kepala kartu: judul 16/600 dengan garis bawah, tinggi min 52px.
class AppCardHeader extends StatelessWidget {
  const AppCardHeader({
    super.key,
    required this.title,
    this.action,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.titleStyle,
  });

  final String title;
  final Widget? action;
  final EdgeInsetsGeometry padding;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: padding,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: titleStyle ?? AppText.sized(16, weight: FontWeight.w600),
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// Label section 13/600 uppercase `ink-2`.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text.toUpperCase(), style: AppText.sectionLabel),
  );
}
