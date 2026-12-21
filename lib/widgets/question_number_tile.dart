import 'package:flutter/widgets.dart';

import '../core/theme/app_text.dart';
import '../core/theme/tokens.dart';

enum QuestionStatus {
  empty('Belum dijawab'),
  answered('Sudah dijawab'),
  doubtful('Ragu-ragu'),
  answeredDoubtful('Dijawab + ragu-ragu');

  const QuestionStatus(this.label);

  final String label;

  static QuestionStatus of({required bool answered, required bool doubtful}) =>
      doubtful
      ? (answered ? QuestionStatus.answeredDoubtful : QuestionStatus.doubtful)
      : (answered ? QuestionStatus.answered : QuestionStatus.empty);
}

/// Kotak nomor soal. Ragu-ragu selalu punya segitiga gelap di kiri atas;
/// "dijawab + ragu" menambah titik hijau di kanan atas. Soal aktif:
/// `primary` + ring `focus-ring`. Status tidak hanya dibedakan lewat warna.
class QuestionNumberTile extends StatelessWidget {
  const QuestionNumberTile({
    super.key,
    required this.number,
    required this.status,
    this.active = false,
    this.width = AppSizes.questionNumber,
    this.height = AppSizes.questionNumber,
  });

  /// Ukuran mobile 44px.
  const QuestionNumberTile.large({
    super.key,
    required this.number,
    required this.status,
    this.active = false,
    this.width = AppSizes.questionNumberMobile,
    this.height = AppSizes.questionNumberMobile,
  });

  final int number;
  final QuestionStatus status;
  final bool active;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final doubtful =
        status == QuestionStatus.doubtful ||
        status == QuestionStatus.answeredDoubtful;
    final (bg, fg) = active
        ? (AppColors.primary, AppColors.white)
        : switch (status) {
            QuestionStatus.empty => (AppColors.qEmpty, AppColors.qEmptyInk),
            QuestionStatus.answered => (AppColors.qAnswered, AppColors.white),
            _ => (AppColors.qDoubtful, AppColors.qDoubtfulInk),
          };

    return Semantics(
      label: 'Soal $number, ${active ? 'aktif, ' : ''}${status.label}',
      excludeSemantics: true,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: AppRadius.mdAll,
          boxShadow: active
              ? const [
                  BoxShadow(color: AppColors.focusRing, spreadRadius: 4),
                  BoxShadow(color: AppColors.white, spreadRadius: 2),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: AppRadius.mdAll,
          child: ColoredBox(
            color: bg,
            child: Stack(
              children: [
                Center(
                  child: Text(
                    '$number',
                    style: AppText.number.copyWith(color: fg),
                  ),
                ),
                if (doubtful && !active)
                  const Positioned(
                    left: 0,
                    top: 0,
                    child: CustomPaint(
                      size: Size(10, 10),
                      painter: _CornerPainter(),
                    ),
                  ),
                if (status == QuestionStatus.answeredDoubtful && !active)
                  Positioned(
                    // Titik 8px + garis putih 1.5px di luar (box-shadow di design).
                    top: 2.5,
                    right: 2.5,
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: AppColors.qAnswered,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.white, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.qDoubtfulInk);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
