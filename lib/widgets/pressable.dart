import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../core/theme/tokens.dart';

/// Keadaan interaksi untuk menggambar hover/pressed/fokus sendiri,
/// tanpa ripple Material.
class PressState {
  const PressState({
    required this.hovered,
    required this.pressed,
    required this.focused,
    required this.enabled,
  });

  final bool hovered;
  final bool pressed;
  final bool focused;
  final bool enabled;
}

/// Dasar tombol/elemen yang bisa ditekan: mouse, sentuh, dan keyboard
/// (Enter/Spasi), dengan ring fokus digambar oleh [builder].
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onTap,
    required this.builder,
    this.semanticLabel,
    this.isButton = true,
    this.checked,
    this.inMutuallyExclusiveGroup = false,
    this.selected,
  });

  final VoidCallback? onTap;
  final Widget Function(BuildContext context, PressState state) builder;
  final String? semanticLabel;
  final bool isButton;
  final bool? checked;
  final bool inMutuallyExclusiveGroup;
  final bool? selected;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onTap != null;

  void _activate() {
    if (_enabled) widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final state = PressState(
      hovered: _hovered && _enabled,
      pressed: _pressed && _enabled,
      focused: _focused && _enabled,
      enabled: _enabled,
    );
    return Semantics(
      button: widget.isButton,
      enabled: _enabled,
      checked: widget.checked,
      inMutuallyExclusiveGroup: widget.inMutuallyExclusiveGroup,
      selected: widget.selected,
      label: widget.semanticLabel,
      onTap: _enabled ? _activate : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _activate(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
          onTap: _enabled ? _activate : null,
          child: widget.builder(context, state),
        ),
      ),
    );
  }
}

/// Ring fokus `focus-ring` 2px di luar elemen.
BoxDecoration? focusRingDecoration(bool focused, BorderRadius radius) => focused
    ? BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(color: AppColors.focusRing, spreadRadius: 2),
        ],
      )
    : null;
