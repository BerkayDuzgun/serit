import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:serit/core/ad_policy.dart';
import 'package:serit/core/readiness.dart';
import 'package:serit/core/store.dart';
import 'package:serit/data/bank.dart';
import 'package:serit/data/lessons.dart';
import 'package:serit/data/lights.dart';
import 'package:serit/data/models.dart';
import 'package:serit/data/parser.dart';
import 'package:serit/data/scenes.dart';
import 'package:serit/data/signs.dart';
import 'package:shared_preferences/shared_preferences.dart';

QuestionBank loadBank() => QuestionBank([
      for (final t in Topic.values)
        ...parseQuestions(File('assets/sorular/${t.file}.txt').readAsStringSync(), t),
      ...signQuestions(),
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

  group('reklam sınırları', () {
    final now = DateTime(2026, 12, 22, 12);
    bool can({int fin = 5, int q = 50, int today = 0, DateTime? last, DateTime? free}) =>
        AdPolicy.canShowInterstitial(
            now: now, finishedSessions: fin, lastSessionQuestions: q, shownToday: today, lastShown: last, adFreeUntil: free);
    test('uygun durumda gösterilir', () => expect(can(), isTrue));
    test('ilk 3 testte yok', () => expect(can(fin: 3), isFalse));
    test('kısa testten sonra yok', () => expect(can(q: 15), isFalse));
    test('günde en fazla 4', () => expect(can(today: 4), isFalse));
    test('12 dakikadan sık değil',
        () => expect(can(last: now.subtract(const Duration(minutes: 11))), isFalse));
    test('reklamsız haktayken yok',
        () => expect(can(free: now.add(const Duration(hours: 1))), isFalse));
  });
}
