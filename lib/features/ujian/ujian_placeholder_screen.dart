import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import '../../core/theme/app_text.dart';
import '../../widgets/layout/exam_header.dart';
import '../../widgets/layout/responsive.dart';
import '../../widgets/widgets.dart';
import '../auth/bloc/auth_bloc.dart';

/// Tujuan sementara setelah "Mulai Ujian". Layar Ujian dikerjakan di fase
/// berikutnya; sesi sudah berjalan di server dan bisa dilanjutkan di web.
class UjianPlaceholderScreen extends StatelessWidget {
  const UjianPlaceholderScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc b) => b.state.user);
    return Scaffold(
      body: Column(
        children: [
          ExamHeader(userName: user?.name ?? '', onHome: () => context.go('/')),
          Expanded(
            child: PageScroll(
              footer: const ExamFooter(),
              child: MaxWidth(
                maxWidth: 640,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.pagePadding,
                    24,
                    context.pagePadding,
                    32,
                  ),
                  child: AppCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Sesi ujian sudah dimulai',
                          style: AppText.sized(18, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Layar ujian di aplikasi sedang disiapkan. Waktu sesi tetap berjalan di server, '
                          'jadi lanjutkan ujian lewat versi web untuk saat ini.',
                          style: AppText.paragraph(15),
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          label: 'Kembali ke Persiapan',
                          variant: AppButtonVariant.secondary,
                          fullWidth: true,
                          onPressed: () => context.go('/persiapan'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
