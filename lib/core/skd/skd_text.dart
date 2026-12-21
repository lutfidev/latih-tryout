import '../../data/models/skd_rules.dart';

/// Teks penilaian dan rentang nomor soal disusun dari [SkdRules], cermin
/// dari `resources/js/lib/skd.ts` di web. Tidak ada angka aturan di sini.
abstract final class SkdText {
  /// Rentang nomor soal tiap subtes, mengikuti urutan subtes.
  static Map<String, ({int from, int to})> questionRanges(SkdRules rules) {
    final ranges = <String, ({int from, int to})>{};
    var next = 1;
    for (final s in rules.subtests) {
      ranges[s.key] = (from: next, to: next + s.questionCount - 1);
      next += s.questionCount;
    }
    return ranges;
  }

  /// ["TWK", "TIU", "TKP"] -> "TWK, TIU, dan TKP".
  static String joinWithDan(List<String> items) {
    if (items.length <= 1) return items.join();
    if (items.length == 2) return '${items[0]} dan ${items[1]}';
    return '${items.sublist(0, items.length - 1).join(', ')}, dan ${items.last}';
  }

  /// Kelompokkan subtes dengan aturan poin yang sama (contoh TWK dan TIU).
  static List<ScoringGroup> scoringGroups(SkdRules rules) {
    final groups = <String, List<SkdSubtestRules>>{};
    for (final s in rules.subtests) {
      final key = [
        s.scoring,
        s.correctPoints,
        s.wrongPoints,
        s.minPoints,
        s.maxPoints,
      ].join('|');
      (groups[key] ??= []).add(s);
    }
    return groups.values.map(ScoringGroup.new).toList();
  }

  /// "Nilai maksimal TWK 150 dan TIU 175" / "Maksimal TWK 150, TIU 175".
  static String maxScoreText(ScoringGroup group, {bool short = false}) {
    final lead = short ? 'Maksimal' : 'Nilai maksimal';
    if (group.subtests.length == 1) return '$lead ${group.sample.maxScore}';
    final parts = group.subtests.map((s) => '${s.code} ${s.maxScore}').toList();
    return '$lead ${short ? parts.join(', ') : joinWithDan(parts)}';
  }

  /// Kalimat penilaian satu kelompok (Landing).
  static String scoringSentence(ScoringGroup group, {bool short = false}) {
    final s = group.sample;
    if (group.scoring == Scoring.weighted) {
      return short
          ? 'Tidak ada jawaban salah. Setiap pilihan bernilai ${s.minPoints}–${s.maxPoints}; kosong bernilai 0. ${maxScoreText(group, short: true)}.'
          : 'Tidak ada jawaban salah. Setiap pilihan bernilai ${s.minPoints} sampai ${s.maxPoints} sesuai tingkat kesesuaiannya. ${maxScoreText(group)}; soal yang tidak dijawab bernilai 0.';
    }
    return short
        ? 'Benar bernilai ${s.correctPoints}; salah atau kosong bernilai ${s.wrongPoints}. ${maxScoreText(group, short: true)}.'
        : 'Jawaban benar bernilai ${s.correctPoints}. Jawaban salah atau tidak dijawab bernilai ${s.wrongPoints}. ${maxScoreText(group)}.';
  }

  /// Ringkasan penilaian satu paragraf (kotak info Persiapan).
  static String scoringSummary(SkdRules rules) {
    final parts = scoringGroups(rules).map((g) {
      final s = g.sample;
      return g.scoring == Scoring.weighted
          ? 'Setiap pilihan ${g.title} bernilai ${s.minPoints}–${s.maxPoints}.'
          : '${g.title} bernilai ${s.correctPoints} untuk jawaban benar dan ${s.wrongPoints} untuk salah atau kosong.';
    });
    final grades = rules.subtests
        .map((s) => '${s.code} ${s.passingGrade}')
        .join(', ');
    return 'Penilaian: ${parts.join(' ')} Contoh ambang batas: $grades.';
  }

  static const _words = [
    'Nol', 'Satu', 'Dua', 'Tiga', 'Empat', 'Lima', //
    'Enam', 'Tujuh', 'Delapan', 'Sembilan', 'Sepuluh',
  ];

  /// 3 -> "Tiga"; di atas sepuluh tetap angka.
  static String countWord(int n) =>
      n >= 0 && n < _words.length ? _words[n] : '$n';
}

class ScoringGroup {
  ScoringGroup(this.subtests);

  final List<SkdSubtestRules> subtests;

  SkdSubtestRules get sample => subtests.first;
  Scoring get scoring => sample.scoring;

  /// Contoh "TWK dan TIU".
  String get title => SkdText.joinWithDan(subtests.map((s) => s.code).toList());
}
