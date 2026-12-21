import 'package:flutter/widgets.dart';

import '../core/theme/app_text.dart';
import '../core/theme/tokens.dart';

/// Bar nilai: `primary` bila memenuhi, `danger` bila di bawah ambang,
/// garis gelap menandai ambang batas.
class ScoreBar extends StatelessWidget {
  const ScoreBar({
    super.key,
    required this.score,
    required this.maxScore,
    required this.passingGrade,
    this.showThresholdLabel = true,
  });

  final int score;
  final int maxScore;
  final int passingGrade;
  final bool showThresholdLabel;

  @override
  Widget build(BuildContext context) {
    final passed = score >= passingGrade;
    final ratio = maxScore <= 0 ? 0.0 : (score / maxScore).clamp(0.0, 1.0);
    final threshold = maxScore <= 0
        ? 0.0
        : (passingGrade / maxScore).clamp(0.0, 1.0);
    return Semantics(
      label: 'Nilai $score dari $maxScore, ambang batas $passingGrade',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 20,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 5,
                      height: 10,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: AppColors.qEmpty,
                          borderRadius: BorderRadius.all(Radius.circular(5)),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 5,
                      height: 10,
                      width: w * ratio,
                      child: Container(
                        decoration: BoxDecoration(
                          color: passed ? AppColors.primary : AppColors.danger,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(5),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: w * threshold - 1,
                      top: 0,
                      width: 2,
                      height: 20,
                      child: const ColoredBox(color: AppColors.ink),
                    ),
                  ],
                ),
              ),
              if (showThresholdLabel)
                SizedBox(
                  height: 20,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: w * threshold,
                        top: 4,
                        child: FractionalTranslation(
                          translation: const Offset(-0.5, 0),
                          child: Text(
                            'Ambang $passingGrade',
                            style: AppText.sized(12, color: AppColors.ink2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
