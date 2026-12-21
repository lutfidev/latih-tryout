import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import '../../core/skd/skd_text.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/tokens.dart';
import '../../data/models/skd_rules.dart';
import '../../widgets/layout/grid.dart';
import '../../widgets/layout/responsive.dart';
import '../../widgets/layout/site_header.dart';
import '../../widgets/state_views.dart';
import '../../widgets/widgets.dart';
import '../auth/bloc/auth_bloc.dart';
import '../skd/skd_rules_cubit.dart';

/// Layar Landing (artboard "Landing · Mobile 390"; tablet mengikuti web 834).
/// Semua angka (jumlah soal, durasi, poin, ambang) dari `GET /skd/rules`.
class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SkdRulesCubit(context.read())..load(),
      child: const _LandingView(),
    );
  }
}

class _LandingView extends StatefulWidget {
  const _LandingView();

  @override
  State<_LandingView> createState() => _LandingViewState();
}

class _LandingViewState extends State<_LandingView> {
  final _strukturKey = GlobalKey();
  final _alurKey = GlobalKey();
  final _penilaianKey = GlobalKey();

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthBloc>().state;
    final authLabel = switch (auth.status) {
      AuthStatus.authenticated => 'Keluar',
      AuthStatus.unauthenticated || AuthStatus.failure => 'Masuk',
      AuthStatus.unknown => null,
    };

    return Scaffold(
      body: Column(
        children: [
          SiteHeader(
            onHome: () => context.go('/'),
            onStart: () => context.go('/persiapan'),
            links: [
              HeaderLink('Struktur SKD', () => _scrollTo(_strukturKey)),
              HeaderLink('Alur Simulasi', () => _scrollTo(_alurKey)),
              HeaderLink('Penilaian', () => _scrollTo(_penilaianKey)),
            ],
            authLabel: authLabel,
            onAuth: auth.status == AuthStatus.authenticated
                ? () =>
                      context.read<AuthBloc>().add(const AuthLogoutRequested())
                : () => context.go('/masuk'),
          ),
          Expanded(
            child: PageScroll(
              footer: const SiteFooter(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Disclaimer(),
                  BlocBuilder<SkdRulesCubit, SkdRulesState>(
                    builder: (context, state) {
                      final rules = state.rules;
                      if (rules != null) {
                        return _LandingContent(
                          rules: rules,
                          strukturKey: _strukturKey,
                          alurKey: _alurKey,
                          penilaianKey: _penilaianKey,
                          onPenilaian: () => _scrollTo(_penilaianKey),
                        );
                      }
                      if (state.error != null) {
                        return ErrorView(
                          message: state.error!,
                          onRetry: () => context.read<SkdRulesCubit>().load(),
                        );
                      }
                      return const LoadingView();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.pagePadding,
        vertical: 10,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Semantics(
        container: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: AppIconView(AppIcon.info, color: AppColors.primary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Simulasi, tidak berafiliasi dengan instansi pemerintah.',
                      style: AppText.sized(13, weight: FontWeight.w600),
                    ),
                    const TextSpan(
                      text: ' Soal dan nilai hanya untuk latihan.',
                    ),
                  ],
                ),
                style: AppText.sized(13, color: AppColors.ink2, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LandingContent extends StatelessWidget {
  const _LandingContent({
    required this.rules,
    required this.strukturKey,
    required this.alurKey,
    required this.penilaianKey,
    required this.onPenilaian,
  });

  final SkdRules rules;
  final GlobalKey strukturKey;
  final GlobalKey alurKey;
  final GlobalKey penilaianKey;
  final VoidCallback onPenilaian;

  @override
  Widget build(BuildContext context) {
    final pad = context.pagePadding;
    final tablet = context.isTablet;
    final wide =
        context.screenWidth >= 640; // `sm` di web: tombol hero berjajar.
    final codes = SkdText.joinWithDan(
      rules.subtests.map((s) => s.code).toList(),
    );
    final ranges = SkdText.questionRanges(rules);
    final groups = SkdText.scoringGroups(rules);
    const checks = [
      'Gratis, cukup daftar dengan email',
      'Nilai keluar setelah selesai',
      'Pembahasan tiap soal',
    ];

    Widget heading(String text) => Semantics(
      header: true,
      child: Text(text, style: AppText.sized(22, weight: FontWeight.w700)),
    );

    final heroButtons = [
      AppButton(
        label: 'Mulai Simulasi',
        size: AppButtonSize.lg,
        fullWidth: !wide,
        trailingIcon: AppIcon.arrowRight,
        onPressed: () => context.go('/persiapan'),
      ),
      AppButton(
        label: 'Ketentuan Penilaian',
        variant: AppButtonVariant.secondary,
        size: AppButtonSize.lg,
        height: 50,
        fullWidth: !wide,
        onPressed: onPenilaian,
      ),
    ];

    return MaxWidth(
      maxWidth: 1440,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Hero + ringkasan
          Padding(
            padding: EdgeInsets.fromLTRB(pad, tablet ? 48 : 32, pad, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'SELEKSI KOMPETENSI DASAR · CPNS',
                  style: AppText.sized(
                    12,
                    weight: FontWeight.w600,
                    color: AppColors.primary,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: Text(
                    'Latihan SKD dengan alur dan tampilan ujian berbasis komputer',
                    style: AppText.sized(
                      28,
                      weight: FontWeight.w700,
                      height: 1.25,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Text(
                      'Kerjakan ${rules.totalQuestions} soal $codes dalam ${rules.durationMinutes} menit, '
                      'lalu lihat nilai per subtes dan pembahasan setiap soal.',
                      style: AppText.paragraph(16),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                if (wide)
                  Row(
                    children: [
                      heroButtons[0],
                      const SizedBox(width: 12),
                      heroButtons[1],
                    ],
                  )
                else ...[
                  heroButtons[0],
                  const SizedBox(height: 18),
                  heroButtons[1],
                ],
                const SizedBox(height: 18),
                Wrap(
                  direction: wide ? Axis.horizontal : Axis.vertical,
                  spacing: wide ? 28 : 8,
                  runSpacing: 8,
                  children: [
                    for (final c in checks)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AppIconView(
                            AppIcon.check,
                            size: 16,
                            strokeWidth: 2.5,
                            color: AppColors.qAnswered,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            c,
                            style: AppText.sized(14, color: AppColors.ink2),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: pad),
            child: _SummaryTable(rules: rules),
          ),

          // Struktur SKD
          Container(
            key: strukturKey,
            margin: const EdgeInsets.only(top: 32),
            padding: EdgeInsets.symmetric(horizontal: pad, vertical: 32),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border.symmetric(
                horizontal: BorderSide(color: AppColors.line),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading('Struktur SKD'),
                const SizedBox(height: 16),
                Text(
                  '${SkdText.countWord(rules.subtests.length)} subtes dalam satu sesi. '
                  'Anda boleh berpindah nomor soal kapan saja.',
                  style: AppText.paragraph(15),
                ),
                const SizedBox(height: 16),
                EqualGrid(
                  columns: tablet ? 2 : 1,
                  children: [
                    for (final s in rules.subtests)
                      _InfoBox(
                        top: Row(
                          children: [
                            AppBadge(
                              '${s.code} · ${s.questionCount} soal',
                              fontSize: 12,
                            ),
                            const Spacer(),
                            Text(
                              'Soal ${ranges[s.key]!.from}–${ranges[s.key]!.to}',
                              style: AppText.sized(13, color: AppColors.ink2),
                            ),
                          ],
                        ),
                        body: s.description,
                      ),
                    _InfoBox(
                      background: AppColors.canvas,
                      top: Text(
                        '${rules.durationMinutes} menit, satu sesi',
                        style: AppText.sized(15, weight: FontWeight.w600),
                      ),
                      body: 'Waktu dihitung mundur sejak ujian dimulai. Saat waktu habis, jawaban dikirim otomatis.',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Alur simulasi
          Padding(
            key: alurKey,
            padding: EdgeInsets.symmetric(horizontal: pad, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading('Alur simulasi'),
                const SizedBox(height: 16),
                EqualGrid(
                  columns: tablet ? 2 : 1,
                  gap: tablet ? 16 : 12,
                  rowGap: 12,
                  children: [
                    for (final (i, step) in [
                      (
                        'Konfirmasi data',
                        'Periksa data peserta, baca tata tertib, dan pelajari arti warna nomor soal.',
                      ),
                      (
                        'Kerjakan ${rules.totalQuestions} soal',
                        'Pilih satu jawaban per soal. Tandai “Ragu-ragu” untuk soal yang ingin Anda periksa lagi.',
                      ),
                      (
                        'Selesai ujian',
                        'Tekan “Selesai Ujian” atau tunggu waktu habis. Jawaban tidak dapat diubah setelah dikirim.',
                      ),
                      (
                        'Lihat hasil',
                        'Nilai per subtes dibandingkan dengan ambang batas, lengkap dengan pembahasan.',
                      ),
                    ].indexed)
                      _StepCard(number: i + 1, title: step.$1, body: step.$2),
                  ],
                ),
              ],
            ),
          ),

          // Ketentuan penilaian
          Padding(
            key: penilaianKey,
            padding: EdgeInsets.fromLTRB(pad, 0, pad, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading('Ketentuan penilaian'),
                const SizedBox(height: 12),
                EqualGrid(
                  columns: tablet ? 2 : 1,
                  gap: 12,
                  children: [
                    for (final g in groups)
                      AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              g.title,
                              style: AppText.sized(15, weight: FontWeight.w600),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              SkdText.scoringSentence(g, short: true),
                              style: AppText.paragraph(14),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: 'Memenuhi ambang batas bila nilai '),
                      TextSpan(
                        text: 'setiap',
                        style: AppText.sized(14, weight: FontWeight.w600),
                      ),
                      TextSpan(
                        text:
                            ' subtes mencapai ambang batasnya. Total maksimal ${rules.totalMaxScore}.',
                      ),
                    ],
                  ),
                  style: AppText.paragraph(14),
                ),
              ],
            ),
          ),

          // CTA
          Padding(
            padding: EdgeInsets.fromLTRB(pad, 0, pad, 32),
            child: _CtaBox(rules: rules),
          ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.top, this.body, this.background});

  final Widget top;
  final String? body;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          top,
          if (body != null) ...[
            const SizedBox(height: 8),
            Text(body!, style: AppText.paragraph(14)),
          ],
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.number,
    required this.title,
    required this.body,
  });

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: AppRadius.mdAll,
              ),
              child: Text(
                '$number',
                style: AppText.sized(
                  16,
                  weight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.sized(15, weight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: AppText.sized(14, color: AppColors.ink2, height: 1.55),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CtaBox extends StatelessWidget {
  const _CtaBox({required this.rules});

  final SkdRules rules;

  @override
  Widget build(BuildContext context) {
    final tablet = context.isTablet;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Siap mencoba satu sesi penuh?',
            style: AppText.sized(
              20,
              weight: FontWeight.w700,
              color: AppColors.white,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Siapkan waktu ${rules.durationMinutes} menit tanpa gangguan dan koneksi internet yang stabil.',
          style: AppText.sized(15, color: AppColors.headerInk2, height: 1.55),
        ),
      ],
    );
    final button = AppButton(
      label: 'Mulai Simulasi',
      variant: AppButtonVariant.inverse,
      size: AppButtonSize.lg,
      height: 50,
      fullWidth: !tablet,
      onPressed: () => context.go('/persiapan'),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: const BoxDecoration(
        color: AppColors.header,
        borderRadius: AppRadius.lgAll,
      ),
      child: tablet
          ? Row(
              children: [
                Expanded(child: text),
                const SizedBox(width: 32),
                button,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [text, const SizedBox(height: 16), button],
            ),
    );
  }
}

/// Tabel "Ringkasan Simulasi SKD" dari aturan.
class _SummaryTable extends StatelessWidget {
  const _SummaryTable({required this.rules});

  final SkdRules rules;

  @override
  Widget build(BuildContext context) {
    final head = AppText.sized(
      12,
      weight: FontWeight.w600,
      color: AppColors.ink2,
    );
    final cell = AppText.sized(14, tabularFigures: true);
    final strong = AppText.sized(
      14,
      weight: FontWeight.w600,
      tabularFigures: true,
    );

    TableRow row(
      List<String> values, {
      required TextStyle style,
      Color? background,
      bool top = true,
      TextStyle? last,
    }) {
      return TableRow(
        decoration: BoxDecoration(
          color: background,
          border: top
              ? const Border(top: BorderSide(color: AppColors.line))
              : null,
        ),
        children: [
          for (var i = 0; i < values.length; i++)
            Padding(
              padding: EdgeInsets.fromLTRB(
                i == 0 ? 16 : 8,
                background == AppColors.canvas && !top ? 10 : 12,
                i == values.length - 1 ? 16 : 8,
                background == AppColors.canvas && !top ? 10 : 12,
              ),
              child: Text(
                values[i],
                textAlign: i == 0 ? TextAlign.left : TextAlign.right,
                style: i == values.length - 1 && last != null
                    ? last
                    : (i == 0 && style == cell ? strong : style),
              ),
            ),
        ],
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.line)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Ringkasan Simulasi SKD',
                      style: AppText.sized(16, weight: FontWeight.w600),
                    ),
                  ),
                ),
                Text(
                  '${rules.durationMinutes} menit',
                  style: AppText.sized(13, color: AppColors.ink2),
                ),
              ],
            ),
          ),
          Table(
            // Proporsi kolom seperti tabel HTML di artboard (auto layout).
            columnWidths: const {
              0: FlexColumnWidth(100),
              1: FlexColumnWidth(62),
              2: FlexColumnWidth(70),
              3: FlexColumnWidth(124),
            },
            children: [
              row(
                ['Subtes', 'Soal', 'Maks.', 'Ambang*'],
                style: head,
                background: AppColors.canvas,
                top: false,
              ),
              for (final s in rules.subtests)
                row([
                  s.code,
                  '${s.questionCount}',
                  '${s.maxScore}',
                  '${s.passingGrade}',
                ], style: cell),
              row(
                [
                  'Total',
                  '${rules.totalQuestions}',
                  '${rules.totalMaxScore}',
                  '—',
                ],
                style: strong,
                background: AppColors.canvas,
                last: AppText.sized(14, color: AppColors.ink2),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: Text(
              '*Contoh ambang batas untuk simulasi. Ambang batas resmi ditetapkan pada setiap periode seleksi.',
              style: AppText.sized(12, color: AppColors.ink2, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
