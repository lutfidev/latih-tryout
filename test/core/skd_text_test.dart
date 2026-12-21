import 'package:flutter_test/flutter_test.dart';
import 'package:latih_tryout/core/format/format.dart';
import 'package:latih_tryout/core/skd/skd_text.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/fixtures.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id'));

  test('rentang nomor soal mengikuti urutan subtes', () {
    final r = SkdText.questionRanges(rules);
    expect(r['twk'], (from: 1, to: 2));
    expect(r['tiu'], (from: 3, to: 4));
    expect(r['tkp'], (from: 5, to: rules.totalQuestions));
  });

  test('joinWithDan', () {
    expect(SkdText.joinWithDan(['A']), 'A');
    expect(SkdText.joinWithDan(['A', 'B']), 'A dan B');
    expect(SkdText.joinWithDan(['A', 'B', 'C']), 'A, B, dan C');
  });

  test('kelompok penilaian dan kalimatnya disusun dari aturan', () {
    final groups = SkdText.scoringGroups(rules);
    expect(groups.map((g) => g.title), ['TWK dan TIU', 'TKP']);
    expect(
      SkdText.scoringSentence(groups[0], short: true),
      'Benar bernilai 4; salah atau kosong bernilai 0. Maksimal TWK 8, TIU 8.',
    );
    expect(
      SkdText.scoringSentence(groups[1], short: true),
      'Tidak ada jawaban salah. Setiap pilihan bernilai 2–5; kosong bernilai 0. Maksimal 15.',
    );
    expect(
      SkdText.scoringSummary(rules),
      contains('Contoh ambang batas: TWK 5, TIU 6, TKP 9.'),
    );
  });

  test('countWord', () {
    expect(SkdText.countWord(3), 'Tiga');
    expect(SkdText.countWord(12), '12');
  });

  test('format WIB dan tanggal kalender', () {
    final t = DateTime.utc(2026, 12, 1, 2, 30);
    expect(AppFormat.dateLongWib(t), 'Selasa, 1 Desember 2026');
    expect(AppFormat.timeWib(t), '09.30 WIB');
    expect(AppFormat.calendarDate('2001-03-14'), '14 Maret 2001');
    expect(AppFormat.initials('Rizky Pratama Nugroho'), 'RP');
    expect(AppFormat.initials('  '), '?');
  });
}
