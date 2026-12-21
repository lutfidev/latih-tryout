import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_text.dart';
import '../core/theme/tokens.dart';

/// Input teks berlabel: tinggi 44px, radius 6px, border `line`
/// (fokus `primary` + ring `focus-ring`, error `danger`).
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.error,
    this.hint,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    this.onChanged,
    this.enabled = true,
    this.inputFormatters,
  });

  final String label;
  final TextEditingController? controller;
  final String? error;
  final String? hint;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.error != null;
    final focused = _focus.hasFocus;
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: color, width: width),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: AppText.sized(14, weight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 6),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdAll,
            boxShadow: focused
                ? const [BoxShadow(color: AppColors.focusRing, spreadRadius: 2)]
                : null,
          ),
          child: SizedBox(
            height: AppSizes.inputHeight,
            child: Semantics(
              label: widget.label,
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                enabled: widget.enabled,
                obscureText: widget.obscureText,
                keyboardType: widget.keyboardType,
                textInputAction: widget.textInputAction,
                autofillHints: widget.autofillHints,
                onSubmitted: widget.onSubmitted,
                onChanged: widget.onChanged,
                inputFormatters: widget.inputFormatters,
                style: AppText.base,
                cursorColor: AppColors.primary,
                cursorWidth: 1.5,
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  enabledBorder: border(
                    hasError ? AppColors.danger : AppColors.line,
                  ),
                  disabledBorder: border(AppColors.line),
                  focusedBorder: border(
                    hasError ? AppColors.danger : AppColors.primary,
                  ),
                  border: border(AppColors.line),
                ),
              ),
            ),
          ),
        ),
        if (hasError || widget.hint != null) ...[
          const SizedBox(height: 6),
          Semantics(
            liveRegion: hasError,
            child: Text(
              widget.error ?? widget.hint!,
              style: AppText.sized(
                13,
                color: hasError ? AppColors.dangerInk : AppColors.ink2,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
