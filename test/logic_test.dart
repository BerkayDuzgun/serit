import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:serit/core/ad_policy.dart';
import 'package:serit/core/backup.dart';
import 'package:serit/core/haptics.dart';
import 'package:serit/core/readiness.dart';
import 'package:serit/core/reminder.dart';
import 'package:serit/core/store.dart';
import 'package:serit/data/achievements.dart';
import 'package:serit/data/bank.dart';
import 'package:serit/data/guide_text.dart';
import 'package:serit/data/lessons.dart';
import 'package:serit/data/lights.dart';
import 'package:serit/data/models.dart';
import 'package:serit/data/parser.dart';
import 'package:serit/data/scenes.dart';
import 'package:serit/data/signs.dart';
import 'package:shared_preferences/shared_preferences.dart';

QuestionBank loadBank() => QuestionBank([
      for (final t in Topic.values)
        for (final f in t.files) ...parseQuestions(File('assets/sorular/$f.txt').readAsStringSync(), t),
      ...signQuestions(),
      ...signMeaningQuestions(),
    ]);

void main() {
  final bank = loadBank();

  group('soru bankası', () {
    test('kimlikler benzersiz', () {
      expect(bank.byId.length, bank.all.length);
    });
    test('soru metinleri tekrar etmiyor', () {
      final seen = <String, String>{};
      for (final q in bank.all.where((q) => q.sign == null)) {
        final key = '${q.text}|${q.scene}|${q.light}';
        expect(seen[key], isNull, reason: '${q.id} ile ${seen[key]} aynı');
        seen[key] = q.id;
      }
    });
    test('her soruda 4 farklı şık ve açıklama var', () {
      for (final q in bank.all) {
        expect(q.options.toSet().length, 4, reason: q.id);
        expect(q.explanation.length, greaterThan(10), reason: q.id);
      }
    });
    test('doğru şık uzunluğuyla kendini belli etmiyor', () {
      for (final q in bank.all.where((q) => q.sign == null && q.sub != 'levha')) {
        final longest = q.options.skip(1).map((o) => o.length).reduce(max);
        final right = q.options[0].length;
        expect(right > longest * 1.35 && right - longest > 12, isFalse, reason: '${q.id}: ${q.options[0]}');
      }
    });
    test('görsel başvuruları var olan görsellere gidiyor', () {
      final lights = {for (final l in dashLights) l.id};
      final signs = {for (final s in trafficSigns) s.id};
      for (final q in bank.all) {
        if (q.scene != null) expect(scenes.containsKey(q.scene), isTrue, reason: q.id);
        if (q.light != null) expect(lights, contains(q.light), reason: q.id);
        if (q.sign != null) expect(signs, contains(q.sign), reason: q.id);
      }
      for (final s in trafficSigns) {
        expect(File(s.asset).existsSync(), isTrue, reason: s.asset);
      }
      for (final l in dashLights) {
        expect(File(l.asset).existsSync(), isTrue, reason: l.asset);
      }
    });
    test('levha adları ve kimlikleri benzersiz', () {
      expect({for (final s in trafficSigns) s.name}.length, trafficSigns.length);
      expect({for (final s in trafficSigns) s.id}.length, trafficSigns.length);
    });
    test('hatalı biçim reddedilir', () {
      expect(() => parseQuestions('@ x a\n? s\n+ d\n- y\n! a', Topic.adab), throwsFormatException);
      expect(() => parseQuestions('@ x a\n? s\n+ d\n+ e', Topic.adab), throwsFormatException);
    });
    test('dersler okunuyor ve her derste konu var', () {
      final l = parseLessons(File('assets/dersler/dersler.txt').readAsStringSync());
      for (final t in Topic.values) {
        expect(l.where((e) => e.topic == t), isNotEmpty);
      }
      for (final e in l) {
        expect(e.subs, isNotEmpty, reason: e.id);
        for (final s in e.subs) {
          expect(bank.all.any((q) => q.topic == e.topic && q.sub == s), isTrue, reason: '${e.id} $s');
        }
      }
    });
    test('taktikler ve direksiyon rehberi okunuyor', () {
      expect(parseTactics(File('assets/rehber/taktikler.txt').readAsStringSync()), hasLength(5));
      expect(parseDriving(File('assets/rehber/direksiyon.txt').readAsStringSync()), hasLength(10));
    });
  });

  group('sahneler', () {
    test('sıra soruları animasyondaki sırayla aynı', () {
      String order(String id) => scenes[id]!.actors.map((a) => a.name).join(' - ');
      for (final id in ['ucarac', 'anayoldonus']) {
        expect(bank.all.firstWhere((q) => q.scene == id).options.first, order(id));
      }
    });
    test('kontrolsüz kavşakta sağdaki araç önce geçer', () {
      // Bir kolun sağındaki kol
      const right = {Arm.south: Arm.east, Arm.east: Arm.north, Arm.north: Arm.west, Arm.west: Arm.south};
      for (final e in scenes.entries) {
        final s = e.value;
        final plain = s.signs.isEmpty &&
            !s.roundabout &&
            s.actors.every((a) => a.kind == Kind.car && a.turn == Turn.straight);
        if (!plain) continue;
        for (var i = 0; i < s.actors.length; i++) {
          for (var j = i + 1; j < s.actors.length; j++) {
            expect(right[s.actors[i].from], isNot(s.actors[j].from), reason: e.key);
          }
        }
      }
    });
  });

  group('sınav', () {
    test('resmî dağılım: 23-12-9-6, tekrar yok', () {
      for (var s = 0; s < 50; s++) {
        final e = bank.buildExam(Random(s));
        expect(e.length, examQuestionCount);
        expect({for (final q in e) q.id}.length, examQuestionCount);
        for (final t in Topic.values) {
          expect(e.where((q) => q.topic == t).length, t.examCount);
        }
      }
    });
    test('az görülen sorular önce gelir', () {
      final first = {for (final q in bank.buildExam(Random(1))) q.id};
      final second = bank.buildExam(Random(2), seenCount: (id) => first.contains(id) ? 1 : 0);
      expect(second.where((q) => first.contains(q.id)).length, lessThan(5));
    });
    test('mini sınav: 20 soru, 5-9-4-2, tekrar yok', () {
      expect(ExamKind.mini.total, 20);
      for (var s = 0; s < 20; s++) {
        final e = bank.buildMiniExam(Random(s));
        expect({for (final q in e) q.id}.length, 20);
        for (final t in Topic.values) {
          expect(e.where((q) => q.topic == t).length, ExamKind.mini.counts[t]);
        }
      }
    });
    test('tür dağılımları resmî tabloyla ve geçme sınırıyla uyumlu', () {
      for (final k in [ExamKind.yeni, ExamKind.sabit, ExamKind.gunun]) {
        expect(k.total, examQuestionCount);
        for (final t in Topic.values) {
          expect(k.counts[t], t.examCount);
        }
      }
      expect(passCorrectFor(examQuestionCount), examPassCorrect);
      expect(passCorrectFor(20), 14);
    });
    test('sabit denemeler resmî dağılımda ve her kuruluşta aynı', () {
      final other = QuestionBank(bank.all.reversed.toList());
      for (var no = 1; no <= fixedExamCount; no++) {
        final e = bank.buildFixedExam(no);
        expect({for (final q in e) q.id}.length, examQuestionCount);
        for (final t in Topic.values) {
          expect(e.where((q) => q.topic == t).length, t.examCount);
        }
        expect([for (final q in other.buildFixedExam(no)) q.id], [for (final q in e) q.id]);
      }
    });
    test('sabit denemeler arasında tekrar az', () {
      final exams = [
        for (var no = 1; no <= fixedExamCount; no++) {for (final q in bank.buildFixedExam(no)) q.id}
      ];
      for (var i = 0; i < exams.length; i++) {
        for (var j = i + 1; j < exams.length; j++) {
          expect(exams[i].intersection(exams[j]).length, lessThanOrEqualTo(15), reason: '${i + 1} ve ${j + 1}');
        }
      }
      // Bir soru, dersin bütün soruları eşit sayıda kullanılmadan yeniden gelmez.
      for (final t in [Topic.ilkyardim, Topic.motor, Topic.adab]) {
        final need = t.examCount * fixedExamCount;
        final most = (need / min(need, bank.of(t).length)).ceil();
        for (final q in bank.of(t)) {
          expect(exams.where((e) => e.contains(q.id)).length, lessThanOrEqualTo(most), reason: q.id);
        }
      }
    });
    test('yeterli havuza yeni soru eklenince sabit denemeler değişmez ve tekrar olmaz', () {
      QuestionBank synthetic(int n) => QuestionBank([
            for (final t in Topic.values)
              for (var i = 1; i <= n; i++)
                Question(
                    id: '${t.name}${i.toString().padLeft(3, '0')}',
                    topic: t,
                    sub: '',
                    text: '$i',
                    options: const ['a', 'b', 'c', 'd'],
                    explanation: ''),
          ]);
      final a = synthetic(700), b = synthetic(1100);
      final all = <String>[];
      for (var no = 1; no <= fixedExamCount; no++) {
        final ids = [for (final q in a.buildFixedExam(no)) q.id];
        expect([for (final q in b.buildFixedExam(no)) q.id], ids);
        all.addAll(ids);
      }
      expect(all.toSet().length, fixedExamCount * examQuestionCount);
    });
    test('sayaç geçen süreyi ölçer, duraklayınca durur', () {
      var t = Duration.zero;
      final c = ExamClock(100, elapsed: () => t)..start();
      expect(c.seconds, 100);
      t = const Duration(milliseconds: 1500);
      expect(c.seconds, 99);
      t = const Duration(seconds: 30); // geciken tik süre kaybettirmez
      expect(c.seconds, 70);
      c
        ..pause()
        ..pause();
      t = const Duration(minutes: 10);
      expect(c.seconds, 70);
      c
        ..start()
        ..start();
      t += const Duration(seconds: 69, milliseconds: 500);
      expect(c.seconds, 1);
      t += const Duration(seconds: 5);
      expect(c.seconds, 0);
    });
    test('şık sırası aynı oturumda sabit, doğru şık her harfe dağılıyor', () {
      final counts = [0, 0, 0, 0];
      for (final q in bank.all) {
        final o = optionOrder(q, 42);
        expect(o, optionOrder(q, 42));
        counts[o.indexOf(0)]++;
      }
      for (final c in counts) {
        expect(c / bank.all.length, inInclusiveRange(.15, .35));
      }
    });
  });

  group('kayıt', () {
    late DateTime t;
    late SharedPreferences prefs;
    Future<AppStore> make() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      t = DateTime(2026, 12, 22, 12);
      return AppStore(prefs, bank, clock: () => t);
    }

    test('karışık çalışma: tekrar eden soru yok, zamanı gelen yanlışlar en çok üçte bir', () async {
      final s = await make();
      expect(s.mixedPractice(15, Random(1)).map((q) => q.id).toSet().length, 15);
      for (final q in bank.of(Topic.motor).take(20)) {
        s.answer(q.id, false);
      }
      final due = {for (final q in s.dueMistakes) q.id};
      for (var i = 0; i < 20; i++) {
        final l = s.mixedPractice(15, Random(i));
        expect(l.map((q) => q.id).toSet().length, 15);
        expect(l.where((q) => due.contains(q.id)).length, 5);
        // En zayıf dersten, yanlışların dışında da soru gelir.
        expect(l.where((q) => q.topic == Topic.motor && !due.contains(q.id)).length, greaterThanOrEqualTo(3));
      }
    });
    test('levha turu rekoru yalnızca artar ve kayıttan okunur', () async {
      final s = await make();
      expect(s.recordRush(0), isFalse);
      expect(s.recordRush(12), isTrue);
      expect(s.recordRush(12), isFalse);
      expect(s.recordRush(7), isFalse);
      await s.flush();
      expect(AppStore(prefs, bank).rushBest, 12);
    });
    test('yanlış, farklı zamanlarda iki doğruyla listeden çıkar', () async {
      final s = await make();
      final id = bank.all.first.id;
      s.answer(id, false);
      expect(s.dueMistakes.length, 1);
      s.answer(id, true);
      expect(s.isMistake(id), isTrue);
      expect(s.dueMistakes, isEmpty);
      s.answer(id, true); // aynı gün ikinci doğru sayılmaz
      expect(s.isMistake(id), isTrue);
      t = t.add(const Duration(days: 1));
      s.answer(id, true);
      expect(s.isMistake(id), isFalse);
      await s.flush();
    });

    test('seri: gün atlanınca sıfırlanır, bugün çözülmediyse bozulmaz', () async {
      final s = await make();
      final id = bank.all.first.id;
      s.answer(id, true);
      t = t.add(const Duration(days: 1));
      expect(s.streak, 1);
      s.answer(id, true);
      expect(s.streak, 2);
      t = t.add(const Duration(days: 2));
      expect(s.streak, 0);
      await s.flush();
    });

    test('sınav puanlanır, kaydedilir ve geri okunur', () async {
      final s = await make();
      final qs = bank.buildExam(Random(3));
      final e = ActiveExam(ids: [for (final q in qs) q.id], seed: 1, remaining: 1000);
      for (var i = 0; i < 40; i++) {
        e.answers[qs[i].id] = i < 35 ? 0 : 2;
      }
      await s.saveActiveExam(e);
      expect(AppStore(prefs, bank).activeExam!.answers.length, 40);
      final r = s.finishExam(e);
      expect((r.correct, r.wrong, r.blank, r.score, r.passed), (35, 5, 10, 70, true));
      expect(r.byTopic.values.reduce((a, b) => a + b), 35);
      await s.flush();
      final again = AppStore(prefs, bank, clock: () => t);
      expect(again.exams.single.score, 70);
      expect(again.activeExam, isNull);
      expect(again.mistakes.length, 5);
      expect(again.solvedToday, 40);
    });

    test('mini sınav 100 üzerinden puanlanır, sınır 14 doğru', () async {
      final s = await make();
      ExamRecord solve(int correct) {
        final qs = bank.buildMiniExam(Random(4));
        return s.finishExam(ActiveExam(
          ids: [for (final q in qs) q.id],
          seed: 1,
          remaining: 80,
          kind: ExamKind.mini,
          duration: ExamKind.mini.duration,
          answers: {for (final (i, q) in qs.indexed) q.id: i < correct ? 0 : 1},
        ));
      }

      final a = solve(13), b = solve(14);
      expect((a.score, a.passed, a.total, a.seconds), (65, false, 20, 1000));
      expect((b.score, b.passed), (70, true));
      expect(s.previousExam(b), same(a));
      expect(s.previousExam(a), isNull);
      await s.flush();
      final again = AppStore(prefs, bank, clock: () => t).exams.last;
      expect((again.kind, again.total, again.score, again.passed), (ExamKind.mini, 20, 70, true));
      expect(again.duration, ExamKind.mini.duration);
    });

    test('sabit deneme numarasıyla saklanır ve kendi önceki sonucuyla karşılaştırılır', () async {
      final s = await make();
      ActiveExam fixed(int no, int correct) {
        final qs = bank.buildFixedExam(no);
        return ActiveExam(
          ids: [for (final q in qs) q.id],
          seed: 1,
          remaining: 60,
          kind: ExamKind.sabit,
          no: no,
          answers: {for (final q in qs.take(correct)) q.id: 0},
        );
      }

      await s.saveActiveExam(fixed(3, 40));
      final active = AppStore(prefs, bank).activeExam!;
      expect((active.kind, active.no, active.title), (ExamKind.sabit, 3, 'Deneme 3'));
      final first = s.finishExam(active);
      final other = s.finishExam(fixed(4, 45));
      final second = s.finishExam(fixed(3, 30));
      expect(s.previousExam(second), same(first));
      expect(s.previousExam(other), same(first));
      expect([for (final r in s.fixedExamRecords(3)) r.score], [80, 60]);
      await s.flush();
      expect(AppStore(prefs, bank).fixedExamRecords(3).length, 2);
    });

    test('tür bilgisi olmayan eski kayıtlar okunur', () async {
      final ids = [for (final q in bank.buildExam(Random(5))) q.id];
      SharedPreferences.setMockInitialValues({
        'state': jsonEncode({
          'stats': {ids.first: [2, 1, 1, -1, 0]},
          'fav': [],
          'days': {'2026-12-21': 50},
          'exams': [
            {
              't': DateTime(2026, 12, 21).millisecondsSinceEpoch,
              'c': 41,
              'w': 6,
              'b': 3,
              's': 1800,
              'k': {'trafik': 20, 'ilkyardim': 9, 'motor': 7, 'adab': 5},
            }
          ],
          'read': [],
          'known': [],
          'examDate': null,
          'goal': 30,
          'theme': 0,
          'scale': 1,
          'onb': true,
          'fin': 1,
          'lastAd': null,
          'adFree': null,
          'adDays': {},
        }),
        'exam': jsonEncode({'ids': ids, 'seed': 9, 'rem': 700, 'i': 12, 'a': {ids.first: 0}, 'm': [ids.last]}),
      });
      final s = AppStore(await SharedPreferences.getInstance(), bank);
      final r = s.exams.single;
      expect((r.score, r.passed, r.total, r.kind, r.no), (82, true, 50, ExamKind.yeni, null));
      expect(r.duration, examDuration);
      expect(s.onboarded, isTrue);
      final e = s.activeExam!;
      expect((e.remaining, e.index, e.total, e.kind), (700, 12, 50, ExamKind.yeni));
      expect(e.duration, examDuration);
      expect(e.marked, {ids.last});
    });

    test('bozuk kayıt uygulamayı çökertmez', () async {
      SharedPreferences.setMockInitialValues({'state': '{bozuk', 'exam': '['});
      final s = AppStore(await SharedPreferences.getInstance(), bank);
      expect(s.stats, isEmpty);
      expect(s.activeExam, isNull);
    });
  });

  test('geçme tahmini mantıklı aralıkta', () {
    Map<Topic, TopicProgress> all(int seen, int known) =>
        {for (final t in Topic.values) t: TopicProgress(seen, known, 100)};
    expect(passProbability(all(0, 0)), lessThan(.01));
    expect(passProbability(all(100, 40)), lessThan(.05));
    expect(passProbability(all(100, 95)), greaterThan(.98));
    expect(passProbability(all(100, 80)), greaterThan(passProbability(all(100, 70))));
  });

  test('levha şıkları birbirini kapsamaz ve her görselin kaynağı yazılı', () {
    final byName = {for (final s in trafficSigns) s.name: s};
    final sources = File('assets/levhalar/KAYNAKLAR.txt').readAsStringSync();
    for (final s in trafficSigns) {
      final d = signDistractors(s, 3);
      expect(d.length, 3, reason: s.id);
      expect(d.any((n) => signsOverlap(s, byName[n]!)), isFalse, reason: s.id);
      expect(sources, contains('\n${s.id}.svg | '));
    }
  });

  group('yedek', () {
    Future<void> fresh(Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);
      AppStore.I = AppStore(await SharedPreferences.getInstance(), bank);
    }

    test('yedekle, sil, geri yükle: çalışma geri gelir', () async {
      await fresh({});
      final q = bank.all.first;
      AppStore.I.answer(q.id, false);
      AppStore.I.toggleFavorite(q.id);
      AppStore.I.recordRush(9);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(drivingListKey, ['kimlik']);
      await Haptics.setEnabled(false);
      final text = await Backup.export();
      await fresh({});
      await Haptics.setEnabled(true);
      AppStore.I.recordTest('eski', 10, 10);
      AppStore.I.recordRush(20);
      expect(AppStore.I.favorites, isEmpty);
      final b = Backup.parse('İşte yedeğim: $text sağlıcakla');
      expect(b.questions, 1);
      await Backup.restore(b);
      expect(AppStore.I.favorites, contains(q.id));
      expect(AppStore.I.stats[q.id]!.seen, 1);
      expect(AppStore.I.testBest, isEmpty);
      expect(AppStore.I.rushBest, 9);
      expect(Haptics.enabled, isFalse);
      expect((await SharedPreferences.getInstance()).getStringList(drivingListKey), ['kimlik']);
      await Haptics.setEnabled(true);
    });

    test('kazanılan rozet geri alınmaz, veri silinince gider', () async {
      await fresh({});
      final s = AppStore.I;
      final qs = bank.all.where((q) => q.scene != null).take(10).toList();
      bool earned() => achievementStates(s).firstWhere((a) => a.badge.title == 'Yol ustası').earned;
      expect(earned(), isFalse);
      for (final q in qs) {
        s.answer(q.id, true);
      }
      expect(earned(), isTrue);
      s.answer(qs.first.id, false);
      expect(earned(), isTrue);
      await s.flush();
      expect(AppStore(await SharedPreferences.getInstance(), bank).badges, contains('Yol ustası'));
      await s.resetProgress();
      expect(earned(), isFalse);
    });

    test('bozuk, yarım veya yabancı metin reddedilir', () async {
      await fresh({});
      final text = await Backup.export();
      for (final bad in ['', 'merhaba', '{}', '{"serit":2}', text.substring(0, text.length ~/ 2),
          text.replaceFirst('"goal":', '"goal":-')]) {
        expect(() => Backup.parse(bad), throwsFormatException, reason: bad);
      }
    });
  });

  test('hatırlatma: saat geçtiyse veya hedef tamamsa yarına kalır, ay sonunu aşar', () {
    const t = TimeOfDay(hour: 20, minute: 0);
    final before = DateTime(2026, 12, 31, 9), after = DateTime(2026, 12, 31, 21);
    expect(nextReminder(before, t, doneToday: false), DateTime(2026, 12, 31, 20));
    expect(nextReminder(before, t, doneToday: true), DateTime(2027, 1, 1, 20));
    expect(nextReminder(after, t, doneToday: false), DateTime(2027, 1, 1, 20));
    final all = reminderTimes(before, t, doneToday: true);
    expect(all.first, DateTime(2027, 1, 1, 20));
    expect(all.last, DateTime(2027, 1, 14, 20));
  });

  group('reklam sınırları', () {
    final now = DateTime(2026, 12, 22, 12);
    bool can({int fin = 5, int q = 50, int today = 0, DateTime? last, DateTime? free}) =>
        AdPolicy.canShowInterstitial(
            now: now, finishedSessions: fin, questionsSinceAd: q, shownToday: today, lastShown: last, adFreeUntil: free);
    test('uygun durumda gösterilir', () => expect(can(), isTrue));
    test('ilk 3 testte yok', () => expect(can(fin: 3), isFalse));
    test('son reklamdan beri 20 soru çözülmediyse yok', () => expect(can(q: 15), isFalse));
    test('günde en fazla 6', () => expect(can(today: 6), isFalse));
    test('8 dakikadan sık değil',
        () => expect(can(last: now.subtract(const Duration(minutes: 7))), isFalse));
    test('kısa testler toplanır, reklamdan sonra sayaç sıfırlanır', () async {
      SharedPreferences.setMockInitialValues({});
      final s = AppStore(await SharedPreferences.getInstance(), bank);
      s.sessionFinished(10);
      expect(can(q: s.questionsSinceAd), isFalse);
      s.sessionFinished(10);
      expect(can(q: s.questionsSinceAd), isTrue);
      s.interstitialShown();
      expect(s.questionsSinceAd, 0);
    });
    test('reklamsız haktayken yok',
        () => expect(can(free: now.add(const Duration(hours: 1))), isFalse));
  });
}
