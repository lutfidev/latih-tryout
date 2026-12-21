import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import '../../core/theme/app_text.dart';
import '../../core/theme/tokens.dart';
import '../../widgets/layout/grid.dart';
import '../../widgets/layout/responsive.dart';
import '../../widgets/widgets.dart';

/// Katalog komponen (artboard "Komponen"), hanya di build debug: `/komponen`.
class KomponenScreen extends StatefulWidget {
  const KomponenScreen({super.key});

  @override
  State<KomponenScreen> createState() => _KomponenScreenState();
}

class _KomponenScreenState extends State<KomponenScreen> {
  bool _doubtful = false;
  bool _checked = false;
  String? _option = 'C';

  @override
  Widget build(BuildContext context) {
    final tablet = context.isTablet;
    const colors = [
      ('Primer', AppColors.primary),
      ('Hover', AppColors.primaryHover),
      ('Pressed', AppColors.primaryPressed),
      ('Header', AppColors.header),
      ('Bahaya', AppColors.danger),
      ('Terpilih', AppColors.selected),
      ('Latar', AppColors.canvas),
      ('Permukaan', AppColors.surface),
      ('Garis', AppColors.line),
      ('Teks', AppColors.ink),
      ('Teks 2', AppColors.ink2),
      ('Ring aktif', AppColors.focusRing),
    ];

    Widget section(String title, List<Widget> children) => AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionLabel(title),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(context.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Komponen', style: AppText.title),
              const SizedBox(height: 6),
              Text(
                'Inter · grid 8px · radius 6–8px · bayangan hanya pada modal.',
                style: AppText.sized(15, color: AppColors.ink2),
              ),
              const SizedBox(height: 32),
              EqualGrid(
                columns: tablet ? 2 : 1,
                gap: 24,
                children: [
                  section('Warna', [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final (name, color) in colors)
                          SizedBox(
                            width: 64,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: color,
                                    borderRadius: AppRadius.mdAll,
                                    border: Border.all(color: AppColors.line),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  name,
                                  style: AppText.sized(
                                    12,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ]),
                  section('Tipografi', [
                    const Text(
                      'Persentase kenaikan jumlah pendaftar adalah ...',
                      style: AppText.question,
                    ),
                    const Text(
                      'Melayani warga sesuai prosedur',
                      style: AppText.option,
                    ),
                    Text(
                      '1 2 3 42 110',
                      style: AppText.number.copyWith(color: AppColors.ink),
                    ),
                    Text(
                      '47:12 · 04:59',
                      style: AppText.timer.copyWith(color: AppColors.ink),
                    ),
                    const Text('Hasil Simulasi SKD', style: AppText.title),
                  ]),
                  section('Tombol · tinggi 44px', [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        AppButton(label: 'Selanjutnya', onPressed: () {}),
                        AppButton(
                          label: 'Sebelumnya',
                          variant: AppButtonVariant.secondary,
                          onPressed: () {},
                        ),
                        const AppButton(label: 'Nonaktif', onPressed: null),
                        DoubtfulButton(
                          active: _doubtful,
                          onPressed: () =>
                              setState(() => _doubtful = !_doubtful),
                        ),
                        AppButton(
                          label: 'Selesai Ujian',
                          variant: AppButtonVariant.danger,
                          onPressed: () {},
                        ),
                        AppButton(
                          label: 'Memuat',
                          loading: true,
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ]),
                  section('Nomor soal · 38px desktop, 44px mobile', [
                    const Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        QuestionNumberTile.large(
                          number: 14,
                          status: QuestionStatus.empty,
                        ),
                        QuestionNumberTile.large(
                          number: 15,
                          status: QuestionStatus.answered,
                        ),
                        QuestionNumberTile.large(
                          number: 17,
                          status: QuestionStatus.doubtful,
                        ),
                        QuestionNumberTile.large(
                          number: 23,
                          status: QuestionStatus.answeredDoubtful,
                        ),
                        QuestionNumberTile.large(
                          number: 42,
                          status: QuestionStatus.empty,
                          active: true,
                        ),
                        QuestionNumberTile(
                          number: 7,
                          status: QuestionStatus.answeredDoubtful,
                        ),
                      ],
                    ),
                  ]),
                  section('Pilihan jawaban', [
                    for (final (label, text) in [
                      ('A', 'Default'),
                      ('B', 'Hover / fokus'),
                      ('C', 'Terpilih'),
                    ]) ...[
                      AnswerOption(
                        label: label,
                        text: text,
                        selected: _option == label,
                        onTap: () => setState(() => _option = label),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ]),
                  section('Badge · timer · status', [
                    const Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AppBadge('TWK'),
                        AppBadge('Benar · +5', tone: AppBadgeTone.success),
                        AppBadge('Salah · 0', tone: AppBadgeTone.danger),
                        AppBadge(
                          'Tidak dijawab · 0',
                          tone: AppBadgeTone.neutral,
                        ),
                        AppBadge('4 dari 5 poin', tone: AppBadgeTone.info),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.header,
                        borderRadius: AppRadius.mdAll,
                      ),
                      child: const Wrap(
                        spacing: 12,
                        children: [
                          TimerPill(
                            remainingSeconds: 2832,
                            warningSeconds: 300,
                          ),
                          TimerPill(remainingSeconds: 299, warningSeconds: 300),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const StatusBanner(
                      passed: true,
                      title: 'Memenuhi Nilai Ambang Batas',
                    ),
                    const SizedBox(height: 10),
                    const StatusBanner(
                      passed: false,
                      title: 'Tidak Memenuhi Nilai Ambang Batas',
                      detail: 'TIU 75, di bawah ambang 80',
                    ),
                  ]),
                  section('Bar nilai dengan ambang batas', [
                    const ScoreBar(score: 75, maxScore: 175, passingGrade: 80),
                    const SizedBox(height: 16),
                    const ScoreBar(score: 120, maxScore: 175, passingGrade: 80),
                  ]),
                  section('Input · modal · sheet', [
                    const AppTextField(
                      label: 'Email',
                      hint: 'Contoh: nama@email.com',
                    ),
                    const SizedBox(height: 16),
                    const AppTextField(
                      label: 'Kata sandi',
                      error: 'Kata sandi wajib diisi.',
                      obscureText: true,
                    ),
                    const SizedBox(height: 16),
                    AppCheckbox(
                      value: _checked,
                      onChanged: (v) => setState(() => _checked = v),
                      label: 'Saya telah membaca dan menyetujui tata tertib simulasi.',
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        AppButton(
                          label: 'Buka modal',
                          variant: AppButtonVariant.secondary,
                          onPressed: () => showAppModal<void>(
                            context,
                            title: 'Judul konfirmasi',
                            body: const Text(
                              'Isi ringkas dan peringatan yang tidak dapat dibatalkan.',
                            ),
                            actions: (ctx) => [
                              AppButton(
                                label: 'Kembali',
                                variant: AppButtonVariant.secondary,
                                onPressed: () => Navigator.of(ctx).pop(),
                              ),
                              AppButton(
                                label: 'Ya, Selesai',
                                variant: AppButtonVariant.danger,
                                onPressed: () => Navigator.of(ctx).pop(),
                              ),
                            ],
                          ),
                        ),
                        AppButton(
                          label: 'Buka lembar',
                          variant: AppButtonVariant.secondary,
                          onPressed: () => showAppSheet<void>(
                            context,
                            title: 'Daftar Soal',
                            builder: (_) => Padding(
                              padding: const EdgeInsets.all(16),
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (var i = 1; i <= 15; i++)
                                    QuestionNumberTile.large(
                                      number: i,
                                      status: QuestionStatus.empty,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ]),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
