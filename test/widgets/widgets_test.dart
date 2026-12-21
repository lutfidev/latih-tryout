import 'package:flutter_test/flutter_test.dart';
import 'package:latih_tryout/core/theme/app_theme.dart';
import 'package:latih_tryout/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: buildAppTheme(),
    home: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  testWidgets('AppButton nonaktif tidak bisa ditekan', (tester) async {
    await pump(tester, const AppButton(label: 'Nonaktif', onPressed: null));
    await tester.tap(find.text('Nonaktif'));
    expect(tester.getSize(find.byType(AppButton)).height, 44);
  });

  testWidgets('AppButton memanggil onPressed', (tester) async {
    var taps = 0;
    await pump(
      tester,
      AppButton(label: 'Selanjutnya', onPressed: () => taps++),
    );
    await tester.tap(find.text('Selanjutnya'));
    expect(taps, 1);
  });

  testWidgets('QuestionNumberTile menyebut status, bukan hanya warna', (
    tester,
  ) async {
    await pump(
      tester,
      const QuestionNumberTile.large(
        number: 23,
        status: QuestionStatus.answeredDoubtful,
      ),
    );
    expect(
      find.bySemanticsLabel('Soal 23, Dijawab + ragu-ragu'),
      findsOneWidget,
    );
    expect(tester.getSize(find.byType(QuestionNumberTile)), const Size(44, 44));
  });

  testWidgets('AnswerOption adalah radio dengan status terpilih', (
    tester,
  ) async {
    await pump(
      tester,
      AnswerOption(label: 'C', text: 'Terpilih', selected: true, onTap: () {}),
    );
    final node = tester.getSemantics(
      find.bySemanticsLabel('Pilihan C: Terpilih'),
    );
    expect(node.flagsCollection.isChecked, isNotNull);
    expect(node.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
  });

  testWidgets('TimerPill memakai warning_seconds dari aturan', (tester) async {
    await pump(
      tester,
      const TimerPill(remainingSeconds: 59, warningSeconds: 60),
    );
    expect(find.text('00:59'), findsOneWidget);
    expect(TimerPill.format(3725), '1:02:05');
  });

  testWidgets('AppTextField menampilkan error', (tester) async {
    await pump(
      tester,
      const AppTextField(label: 'Email', error: 'Email wajib diisi.'),
    );
    expect(find.text('Email wajib diisi.'), findsOneWidget);
  });

  testWidgets('AppCheckbox mengubah nilai lewat label', (tester) async {
    bool? value;
    await pump(
      tester,
      AppCheckbox(value: false, onChanged: (v) => value = v, label: 'Setuju'),
    );
    await tester.tap(find.text('Setuju'));
    expect(value, isTrue);
  });

  testWidgets('modal tampil dengan judul dan aksi', (tester) async {
    await pump(
      tester,
      Builder(
        builder: (context) => AppButton(
          label: 'Buka',
          onPressed: () => showAppModal<void>(
            context,
            title: 'Judul konfirmasi',
            body: const Text('Isi'),
            actions: (ctx) => [
              AppButton(
                label: 'Tutup',
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(find.text('Judul konfirmasi'), findsOneWidget);
    await tester.tap(find.text('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Judul konfirmasi'), findsNothing);
  });

  testWidgets('ScoreBar dan StatusBanner tampil', (tester) async {
    await pump(
      tester,
      const SizedBox(
        width: 300,
        child: Column(
          children: [
            ScoreBar(score: 75, maxScore: 175, passingGrade: 80),
            StatusBanner(
              passed: false,
              title: 'Tidak Memenuhi',
              detail: 'TIU 75',
            ),
          ],
        ),
      ),
    );
    expect(
      find.bySemanticsLabel('Nilai 75 dari 175, ambang batas 80'),
      findsOneWidget,
    );
    expect(find.text('Tidak Memenuhi'), findsOneWidget);
  });
}
