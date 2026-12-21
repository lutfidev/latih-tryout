import 'package:flutter/widgets.dart';

import '../core/theme/app_text.dart';
import '../core/theme/tokens.dart';
import 'app_icons.dart';
import 'pressable.dart';

/// Checkbox berlabel; seluruh label bisa ditekan (target ≥ 44px).
/// Kotak 22px, terisi `primary` saat dicentang (seperti `accent-color`).
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.textStyle,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      isButton: false,
      checked: value,
      semanticLabel: label,
      builder: (context, state) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: value ? AppColors.primary : AppColors.surface,
                  borderRadius: const BorderRadius.all(Radius.circular(3)),
                  border: Border.all(
                    color: value
                        ? AppColors.primary
                        : state.hovered
                        ? AppColors.ink2
                        : AppColors.optionRing,
                    width: value ? 1 : 1.5,
                  ),
                  boxShadow: state.focused
                      ? const [
                          BoxShadow(
                            color: AppColors.focusRing,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
                child: value
                    ? const Center(
                        child: AppIconView(
                          AppIcon.check,
                          size: 16,
                          strokeWidth: 3,
                          color: AppColors.white,
                        ),
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ExcludeSemantics(
                child: Text(
                  label,
                  style: textStyle ?? AppText.sized(15, height: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
