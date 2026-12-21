import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Ikon garis dari design (gaya lucide, stroke 2). Warna mengikuti [color].
enum AppIcon {
  info(
    '<circle cx="12" cy="12" r="10"/><line x1="12" y1="11" x2="12" y2="16"/><line x1="12" y1="8" x2="12.01" y2="8"/>',
  ),
  check('<polyline points="20 6 9 17 4 12"/>'),
  close(
    '<line x1="6" y1="6" x2="18" y2="18"/><line x1="18" y1="6" x2="6" y2="18"/>',
  ),
  arrowRight(
    '<line x1="5" y1="12" x2="19" y2="12"/><polyline points="12 5 19 12 12 19"/>',
  ),
  arrowLeft(
    '<line x1="19" y1="12" x2="5" y2="12"/><polyline points="12 19 5 12 12 5"/>',
  ),
  menu(
    '<line x1="4" y1="7" x2="20" y2="7"/><line x1="4" y1="12" x2="20" y2="12"/><line x1="4" y1="17" x2="20" y2="17"/>',
  ),
  clock(
    '<circle cx="12" cy="13" r="8"/><polyline points="12 9 12 13 14.5 15"/><line x1="9" y1="2" x2="15" y2="2"/>',
  ),
  flag('<path d="M5 21V4"/><path d="M5 4h11l-2 4 2 4H5"/>'),
  flagFilled(
    '<path d="M5 21V4" fill="none"/><path d="M5 4h11l-2 4 2 4H5" fill="currentColor"/>',
  );

  const AppIcon(this.body);

  final String body;
}

class AppIconView extends StatelessWidget {
  const AppIconView(
    this.icon, {
    super.key,
    this.size = 18,
    this.color,
    this.strokeWidth = 2,
  });

  final AppIcon icon;
  final double size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final color =
        this.color ??
        DefaultTextStyle.of(context).style.color ??
        const Color(0xFF000000);
    final hex =
        '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final svg =
        '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" '
        'fill="none" stroke="$hex" color="$hex" stroke-width="$strokeWidth" stroke-linecap="round" '
        'stroke-linejoin="round">${icon.body.replaceAll('currentColor', hex)}</svg>';
    return ExcludeSemantics(
      child: Opacity(
        opacity: color.a,
        child: SvgPicture.string(svg, width: size, height: size),
      ),
    );
  }
}
