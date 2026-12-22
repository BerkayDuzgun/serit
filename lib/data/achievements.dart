import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'bank.dart';
import 'models.dart';
import 'signs.dart';
import 'topic_tests.dart';

/// Rozetlerin dayandığı sayılar. Tamamı [AppStore] kaydından hesaplanır.
class AchievementData {
  AchievementData(AppStore s)
      : answered = s.stats.values.fold(0, (a, b) => a + b.seen),
        fixed = s.stats.values.where((q) => q.last && q.correct < q.seen).length,
        bestDay = s.days.values.fold(0, max),
        longestStreak = _longestStreak(s.days),
        lessons = s.readLessons.length,
        signs = trafficSigns.where((t) => s.knownSigns.contains(t.id)).length,
        scenes = s.bank.all.where((q) => q.scene != null && (s.stats[q.id]?.last ?? false)).length,
        known = {for (final t in Topic.values) t: s.progress(t).known},
        daily = s.dailyDone,
        perfectTests = s.testBest.values.where((v) => v >= topicTestSize).length {
    // Mini sınavlar gerçek sınav uzunluğunda olmadığı için sınav rozetlerine sayılmaz.
    final full = s.exams.where((e) => e.total == examQuestionCount).toList();
    exams = full.length;
    passed = full.where((e) => e.passed).length;
    bestScore = full.fold(0, (a, e) => max(a, e.score));
    fixedExams = {for (final e in full) if (e.kind == ExamKind.sabit) e.no}.length;
    var run = 0, best = 0;
    for (final e in full) {
      run = e.passed ? run + 1 : 0;
      best = max(best, run);
    }
    passRun = best;
  }

  final int answered, fixed, bestDay, longestStreak, lessons, signs, scenes, daily, perfectTests;
  final Map<Topic, int> known;
  late final int exams, passed, bestScore, fixedExams, passRun;
}

/// Kayıttaki en uzun art arda çalışma serisi.
int longestStreak(Map<String, int> days) => _longestStreak(days);

int _longestStreak(Map<String, int> days) {
  final idx = <int>[];
  for (final e in days.entries) {
    final d = DateTime.tryParse(e.key);
    if (d == null || e.value <= 0) continue;
    idx.add(DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay);
  }
  idx.sort();
  var best = 0, run = 0;
  int? prev;
  for (final i in idx) {
    if (i == prev) continue;
    run = prev != null && i == prev + 1 ? run + 1 : 1;
    best = max(best, run);
    prev = i;
  }
  return best;
}

class Achievement {
  const Achievement(this.title, this.goal, this.icon, this.shape, this.color, this.target, this.value);
  final String title;

  /// Rozetin nasıl kazanıldığı.
  final String goal;
  final IconData icon;
  final GlyphShape shape;
  final Color color;
  final int target;
  final int Function(AchievementData d) value;
}

/// Bir rozetin güncel durumu.
class AchievementState {
  const AchievementState(this.badge, this.current, this.earned);
  final Achievement badge;
  final int current;
  final bool earned;
  double get ratio => (current / badge.target).clamp(0.0, 1.0);
}

List<AchievementState> achievementStates(AppStore s) {
  final d = AchievementData(s);
  // Kazanılan rozet geri alınmaz: sonradan yapılan bir yanlış sayıyı düşürse de kayıtta kalır.
  // Bildirim gerekmez; bu liste her kayıt değişiminde yeniden hesaplanır ve ardından yazılır.
  return [
    for (final a in achievements)
      if (a.value(d) case final v)
        AchievementState(a, v, s.badges.contains(a.title) || (v >= a.target && s.badges.add(a.title))),
  ];
}

const _yesil = Color(0xFF007F66), _kahve = Color(0xFFA85510), _mor = Color(0xFF8A3FA6);

final achievements = <Achievement>[
  // Soru
  Achievement('Kontak açıldı', 'İlk sorunu cevapla', Icons.key, GlyphShape.daire, Yol.mavi, 1, (d) => d.answered),
  Achievement('Mahalle turu', '100 soru cevapla', Icons.directions_car, GlyphShape.daire, Yol.mavi, 100,
      (d) => d.answered),
  Achievement('Şehirler arası', '500 soru cevapla', Icons.location_city, GlyphShape.dikdortgen, Yol.mavi, 500,
      (d) => d.answered),
  Achievement('Uzun yol', '2000 soru cevapla', Icons.route, GlyphShape.dikdortgen, _yesil, 2000, (d) => d.answered),
  Achievement('Dolu depo', 'Bir günde 50 soru cevapla', Icons.local_gas_station, GlyphShape.dikdortgen, Yol.mavi, 50,
      (d) => d.bestDay),
  Achievement('Rota düzeltildi', 'Yanlış yaptığın 25 soruyu sonradan doğru cevapla', Icons.replay,
      GlyphShape.sekizgen, Yol.kirmizi, 25, (d) => d.fixed),
  // Seri
  Achievement('Üç gün üst üste', 'Art arda 3 gün çalış', Icons.local_fire_department, GlyphShape.baklava, Yol.sari, 3,
      (d) => d.longestStreak),
  Achievement('Bir hafta yolda', 'Art arda 7 gün çalış', Icons.local_fire_department, GlyphShape.baklava, Yol.sari, 7,
      (d) => d.longestStreak),
  Achievement('Ana yolda', 'Art arda 30 gün çalış', Icons.local_fire_department, GlyphShape.baklava, Yol.sari, 30,
      (d) => d.longestStreak),
  // Sınav
  Achievement('İlk deneme', '50 soruluk bir deneme bitir', Icons.timer_outlined, GlyphShape.daire, Yol.mavi, 1,
      (d) => d.exams),
  Achievement('Baraj aşıldı', 'Bir denemede geçme puanına ulaş', Icons.flag, GlyphShape.daire, _yesil, 1,
      (d) => d.passed),
  Achievement('İstikrarlı', 'Art arda 3 denemede geç', Icons.trending_up, GlyphShape.dikdortgen, _yesil, 3,
      (d) => d.passRun),
  Achievement('Doksan üstü', 'Bir denemeden en az 90 puan al', Icons.speed, GlyphShape.daire, Yol.kirmizi, 90,
      (d) => d.bestScore),
  Achievement('Bütün denemeler', 'Numaralı $fixedExamCount denemenin hepsini çöz', Icons.done_all,
      GlyphShape.dikdortgen, Yol.mavi, fixedExamCount, (d) => d.fixedExams),
  Achievement('Haftalık randevu', 'Günün sınavını 7 ayrı gün için çöz', Icons.event_available, GlyphShape.dikdortgen,
      _mor, 7, (d) => d.daily),
  // Konu
  Achievement('İlk durak', '5 konu anlatımı oku', Icons.menu_book, GlyphShape.dikdortgen, _kahve, 5,
      (d) => d.lessons),
  Achievement('Tam puan', '10 konu testini hatasız bitir', Icons.checklist, GlyphShape.dikdortgen, Yol.mavi, 10,
      (d) => d.perfectTests),
  Achievement('Yol ustası', '10 animasyonlu soruyu doğru cevapla', Icons.play_arrow, GlyphShape.baklava, Yol.sari,
      10, (d) => d.scenes),
  Achievement('Levha avcısı', 'Kartlarda 25 levhayı bil', Icons.priority_high, GlyphShape.ucgen, Yol.kirmizi, 25,
      (d) => d.signs),
  Achievement('Levha arşivi', 'Kartlardaki bütün levhaları bil', Icons.collections_bookmark, GlyphShape.sekizgen,
      Yol.kirmizi, trafficSigns.length, (d) => d.signs),
  // Ders
  for (final (t, name, n) in const [
    (Topic.trafik, 'Yol bilgisi', 150),
    (Topic.ilkyardim, 'İlk müdahale', 80),
    (Topic.motor, 'Kaput altı', 70),
    (Topic.adab, 'Saygılı sürücü', 50),
  ])
    Achievement(name, '${t.title} dersinde $n soruyu bil', topicIcon(t), GlyphShape.dikdortgen, Yol.ders(t), n,
        (d) => d.known[t]!),
];
