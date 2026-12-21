import 'package:flutter/widgets.dart';

import '../../core/theme/tokens.dart';

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Lebar tablet ke atas (`md`, artboard 834).
  bool get isTablet => screenWidth >= AppBreakpoints.md;

  /// Padding horizontal halaman: 16px mobile, 32px tablet.
  double get pagePadding => isTablet ? 32 : 16;
}

/// Batasi lebar konten dan pusatkan (seperti `mx-auto max-w-*` di web).
class MaxWidth extends StatelessWidget {
  const MaxWidth({super.key, required this.maxWidth, required this.child});

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// Halaman yang bisa digulir dengan footer menempel di bawah bila konten pendek.
class PageScroll extends StatelessWidget {
  const PageScroll({
    super.key,
    required this.child,
    this.footer,
    this.controller,
  });

  final Widget child;
  final Widget? footer;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      controller: controller,
      slivers: [
        SliverToBoxAdapter(child: child),
        if (footer != null)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [footer!],
            ),
          ),
      ],
    );
  }
}
