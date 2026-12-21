import 'package:flutter/widgets.dart';

import '../core/theme/app_text.dart';
import '../core/theme/tokens.dart';
import 'pressable.dart';

/// Pilihan jawaban: tinggi min 52px, lingkaran huruf 30px. Terpilih =
/// latar `selected`, border 2px `primary`, lingkaran terisi `primary`.
/// Semantik radio (`checked`, dalam grup saling eksklusif).
class AnswerOption extends StatelessWidget {
  const AnswerOption({
    super.key,
    required this.label,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String text;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      isButton: false,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      semanticLabel: 'Pilihan $label: $text',
      builder: (context, state) {
        final highlight = state.hovered || state.focused || state.pressed;
        return Container(
          constraints: const BoxConstraints(
            minHeight: AppSizes.optionMinHeight,
          ),
          padding: selected
              ? const EdgeInsets.symmetric(horizontal: 15, vertical: 9)
              : const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.selected
                : highlight
                ? AppColors.hoverSurface
                : AppColors.surface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : highlight
                  ? AppColors.focusRing
                  : AppColors.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: AppSizes.optionCircle,
                height: AppSizes.optionCircle,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.primary : null,
                  border: selected
                      ? null
                      : Border.all(
                          color: highlight
                              ? AppColors.primary
                              : AppColors.optionRing,
                          width: 1.5,
                        ),
                ),
                child: Text(
                  label,
                  style: AppText.sized(
                    14,
                    weight: FontWeight.w600,
                    color: selected
                        ? AppColors.white
                        : highlight
                        ? AppColors.primary
                        : AppColors.qEmptyInk,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    text,
                    style: AppText.option.copyWith(
                      color: selected ? AppColors.selectedInk : AppColors.ink,
                      fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
