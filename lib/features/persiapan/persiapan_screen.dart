import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import '../../core/format/format.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/tokens.dart';
import '../../data/models/skd_rules.dart';
import '../../data/models/user.dart';
import '../../widgets/layout/exam_header.dart';
import '../../widgets/layout/responsive.dart';
import '../../widgets/state_views.dart';
import '../../widgets/widgets.dart';
import '../auth/bloc/auth_bloc.dart';
import 'bloc/persiapan_bloc.dart';

/// Layar Persiapan Ujian (artboard "Persiapan · Mobile 390"; tablet
/// mengikuti web 834). Data peserta dari `/auth/me`, aturan dari
/// `/skd/rules`, nomor sesi dari `/exam-sessions`.
class PersiapanScreen extends StatelessWidget {
  const PersiapanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          PersiapanBloc(skd: context.read(), sessions: context.read())
            ..add(const PersiapanStarted()),
      child: const _PersiapanView(),
    );
  }
}

class _PersiapanView extends StatelessWidget {
  const _PersiapanView();

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc b) => b.state.user);
    if (user == null) return const Scaffold(body: LoadingView());

    return BlocListener<PersiapanBloc, PersiapanState>(
      listenWhen: (a, b) =>
          a.startedSession == null && b.startedSession != null,
      listener: (context, state) =>
          context.go('/ujian/${state.startedSession!.id}'),
      child: Scaffold(
        body: Column(
          children: [
            ExamHeader(userName: user.name, onHome: () => context.go('/')),
            Expanded(
              child: PageScroll(
                footer: const ExamFooter(),
                child: BlocBuilder<PersiapanBloc, PersiapanState>(
                  builder: (context, state) => switch (state.status) {
                    PersiapanStatus.loading => const LoadingView(),
                    PersiapanStatus.failure => ErrorView(
                      message: state.error ?? 'Gagal memuat data persiapan.',
                      onRetry: () => context.read<PersiapanBloc>().add(
                        const PersiapanStarted(),
                      ),
                    ),
                    PersiapanStatus.ready => _PersiapanContent(
                      user: user,
                      state: state,
                    ),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersiapanContent extends StatelessWidget {
  const _PersiapanContent({required this.user, required this.state});

  final User user;
  final PersiapanState state;

  @override
  Widget build(BuildContext context) {
    final rules = state.rules!;
    final running = state.running;
    final pad = context.pagePadding;

    return MaxWidth(
      maxWidth: 1184,
      child: Padding(
        padding: EdgeInsets.fromLTRB(pad, 24, pad, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Tahap 1 dari 3 · Persiapan',
              style: AppText.sized(
                13,
                weight: FontWeight.w500,
                color: AppColors.ink2,
              ),
            ),
            const SizedBox(height: 6),
            Semantics(
              header: true,
              child: Text(
                'Persiapan Ujian',
                style: AppText.sized(24, weight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Periksa data Anda, baca tata tertib, lalu mulai ujian.',
              style: AppText.sized(15, color: AppColors.ink2, height: 1.55),
            ),
            if (running != null) ...[
              const SizedBox(height: 20),
              AppAlert(
                child: Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: 'Anda masih punya '),
                      TextSpan(
                        text: 'Sesi ${running.sequence}',
                        style: AppText.sized(14, weight: FontWeight.w600),
                      ),
                      const TextSpan(
                        text: ' yang sedang berjalan. Waktunya tetap berjalan; lanjutkan untuk menyelesaikannya.',
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            _DataPeserta(user: user, rules: rules, state: state),
            const SizedBox(height: 20),
            _TataTertib(rules: rules),
            const SizedBox(height: 20),
            const _Legend(),
            const SizedBox(height: 20),
            _Agreement(state: state),
          ],
        ),
      ),
    );
  }
}

class _DataPeserta extends StatelessWidget {
  const _DataPeserta({
    required this.user,
    required this.rules,
    required this.state,
  });

  final User user;
  final SkdRules rules;
  final PersiapanState state;

  @override
  Widget build(BuildContext context) {
    final tablet = context.isTablet;
    final time = state.sessionTime!;
    final rows = <(String, String, bool, bool)>[
      // (label, nilai, tebal, angka tabular)
      ('Nama', user.name, true, false),
      ('No. peserta', user.participantNumber, true, true),
      (
        'Tanggal lahir',
        user.birthDate == null ? '—' : AppFormat.calendarDate(user.birthDate!),
        false,
        false,
      ),
      if (tablet) ('Jenis tes', 'Simulasi SKD CPNS', false, false),
      (
        'Sesi',
        'Sesi ${state.sequence} · ${AppFormat.dateLongWib(time)} · ${AppFormat.timeWib(time)}',
        false,
        false,
      ),
      (
        'Durasi',
        '${rules.durationMinutes} menit · ${rules.totalQuestions} soal',
        false,
        false,
      ),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppCardHeader(title: 'Data Peserta'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, row) in rows.indexed)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: i == rows.length - 1
                        ? null
                        : const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: AppColors.lineSoft),
                            ),
                          ),
                    child: _DataRow(
                      label: row.$1,
                      value: row.$2,
                      strong: row.$3,
                      tabular: row.$4,
                      inline: tablet,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({
    required this.label,
    required this.value,
    required this.strong,
    required this.tabular,
    required this.inline,
  });

  final String label;
  final String value;
  final bool strong;
  final bool tabular;

  /// Tablet: label di kolom 136px, nilai di sampingnya.
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppText.sized(
      15,
      weight: strong ? FontWeight.w600 : FontWeight.w400,
      tabularFigures: tabular,
    );
    final labelText = Text(
      label,
      style: AppText.sized(inline ? 15 : 13, color: AppColors.ink2),
    );
    if (inline) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 136, child: labelText),
          Expanded(child: Text(value, style: valueStyle)),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        labelText,
        const SizedBox(height: 2),
        Text(value, style: valueStyle),
      ],
    );
  }
}

class _TataTertib extends StatelessWidget {
  const _TataTertib({required this.rules});

  final SkdRules rules;

  @override
  Widget build(BuildContext context) {
    final strong = AppText.sized(15, weight: FontWeight.w600, height: 1.6);
    final items = <List<InlineSpan>>[
      [
        const TextSpan(text: 'Waktu pengerjaan '),
        TextSpan(text: '${rules.durationMinutes} menit', style: strong),
        TextSpan(
          text:
              ' untuk ${rules.totalQuestions} soal, dihitung mundur sejak “Mulai Ujian” ditekan.',
        ),
      ],
      [
        const TextSpan(
          text: 'Pilih satu jawaban untuk setiap soal. Jawaban tersimpan otomatis.',
        ),
      ],
      [
        const TextSpan(
          text: 'Buka “Daftar Soal” untuk melompat ke nomor tertentu, atau gunakan “Sebelumnya” dan “Selanjutnya”.',
        ),
      ],
      [
        const TextSpan(
          text: 'Tekan “Ragu-ragu” untuk menandai soal yang ingin diperiksa lagi. Soal ragu-ragu yang sudah dijawab tetap dinilai.',
        ),
      ],
      [
        const TextSpan(
          text: 'Jangan memuat ulang atau menutup aplikasi. Waktu tetap berjalan.',
        ),
      ],
      [
        const TextSpan(text: '“Selesai Ujian” mengakhiri sesi. '),
        TextSpan(
          text: 'Jawaban tidak dapat diubah setelah dikirim.',
          style: strong,
        ),
      ],
      [const TextSpan(text: 'Jika waktu habis, jawaban dikirim otomatis.')],
      [
        const TextSpan(
          text: 'Kerjakan secara mandiri tanpa bantuan orang lain atau bahan referensi.',
        ),
      ],
    ];
    final body = AppText.sized(15, height: 1.6);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppCardHeader(title: 'Tata Tertib Simulasi'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, spans) in items.indexed) ...[
                  if (i > 0) const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 20,
                        child: Text(
                          '${i + 1}.',
                          textAlign: TextAlign.right,
                          style: body,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text.rich(
                          TextSpan(children: spans),
                          style: body,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    const items = [
      (QuestionStatus.empty, false, 'Belum ada pilihan jawaban.'),
      (QuestionStatus.answered, false, 'Jawaban tersimpan.'),
      (QuestionStatus.doubtful, false, 'Ditandai, belum dijawab.'),
      (QuestionStatus.answeredDoubtful, false, 'Sudah dijawab, tetap dinilai.'),
      (QuestionStatus.empty, true, 'Soal yang sedang ditampilkan.'),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppCardHeader(title: 'Arti warna nomor soal'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (status, active, desc)) in items.indexed) ...[
                  if (i > 0) const SizedBox(height: 12),
                  Row(
                    children: [
                      ExcludeSemantics(
                        child: QuestionNumberTile.large(
                          number: 12,
                          status: status,
                          active: active,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              active ? 'Soal aktif' : status.label,
                              style: AppText.sized(15, weight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              desc,
                              style: AppText.sized(14, color: AppColors.ink2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Agreement extends StatelessWidget {
  const _Agreement({required this.state});

  final PersiapanState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PersiapanBloc>();
    final running = state.running;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (running == null) ...[
            AppCheckbox(
              value: state.agreed,
              onChanged: (v) => bloc.add(PersiapanAgreementChanged(v)),
              label: 'Saya telah membaca dan menyetujui tata tertib simulasi, dan data peserta sudah benar.',
            ),
            const SizedBox(height: 16),
          ],
          if (state.startError != null) ...[
            AppAlert.text(state.startError!, tone: AppAlertTone.danger),
            const SizedBox(height: 16),
          ],
          if (running != null)
            AppButton(
              label: 'Lanjutkan Ujian',
              size: AppButtonSize.lg,
              fullWidth: true,
              onPressed: () => context.go('/ujian/${running.id}'),
            )
          else
            AppButton(
              label: state.starting ? 'Memulai…' : 'Mulai Ujian',
              size: AppButtonSize.lg,
              fullWidth: true,
              loading: state.starting,
              onPressed: state.agreed
                  ? () => bloc.add(const PersiapanExamStartRequested())
                  : null,
            ),
          if (running == null && !state.agreed) ...[
            const SizedBox(height: 16),
            Text(
              'Centang persetujuan untuk mengaktifkan tombol.',
              textAlign: TextAlign.center,
              style: AppText.sized(13, color: AppColors.ink2),
            ),
          ],
          const SizedBox(height: 16),
          AppButton(
            label: 'Kembali',
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.lg,
            height: 50,
            fullWidth: true,
            onPressed: () => context.go('/'),
          ),
        ],
      ),
    );
  }
}
