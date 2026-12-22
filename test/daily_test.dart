import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:serit/core/backup.dart';
import 'package:serit/core/store.dart';
import 'package:serit/data/bank.dart';
import 'package:serit/data/daily.dart';
import 'package:serit/data/models.dart';
import 'package:serit/data/parser.dart';
import 'package:serit/data/signs.dart';
import 'package:serit/data/topic_tests.dart';
import 'package:serit/screens/exam_list.dart';
import 'package:serit/screens/topic_tests.dart';
import 'package:serit/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

final bank = QuestionBank([
  for (final t in Topic.values)
    for (final f in t.files) ...parseQuestions(File('assets/sorular/$f.txt').readAsStringSync(), t),
  ...signQuestions(),
  ...signMeaningQuestions(),
]);

List<String> ids(List<Question> qs) => [for (final q in qs) q.id];

Question fake(String id, {Topic topic = Topic.motor, String sub = 'fren'}) => Question(
    id: id, topic: topic, sub: sub, text: id, options: const ['a', 'b', 'c', 'd'], explanation: '');

void main() {
  final today = DateTime(2026, 12, 22, 12);

  Future<AppStore> store([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    return AppStore(await SharedPreferences.getInstance(), bank, clock: () => today);
  }

  ExamRecord solve(AppStore s, DateTime day, int correct) {
    final qs = bank.buildDailyExam(day);
    return s.finishExam(ActiveExam(
      ids: ids(qs),
      seed: 1,
      remaining: 60,
      kind: ExamKind.gunun,
      no: dayCode(day),
      answers: {for (final (i, q) in qs.indexed) q.id: i < correct ? 0 : 1},
    ));
  }

  group('günün sınavı', () {
    test('gün kodu geri çevrilir, sıra yaz saatinden ve yıl sonundan etkilenmez', () {
      expect(dayCode(today), 20261222);
      expect(dayOfCode(20261222), DateTime(2026, 12, 22));
      expect(dayIndex(DateTime(2027, 1, 1)) - dayIndex(DateTime(2026, 12, 31, 23, 59)), 1);
      expect(ExamKind.gunun.label(20261222), '22 Aralık sınavı');
      expect(ExamKind.gunun.label(null), 'Günün sınavı');
    });

    test('yalnızca bugün ve son 30 gün açık', () {
      expect(dailyOpen(today, today), isTrue);
      expect(dailyOpen(DateTime(2026, 11, 22), today), isTrue);
      expect(dailyOpen(DateTime(2026, 11, 21), today), isFalse);
      expect(dailyOpen(DateTime(2026, 12, 23), today), isFalse);
    });

    test('resmî dağılım, tekrar yok, en az 3 animasyon, her cihazda aynı', () {
      final other = QuestionBank(bank.all.reversed.toList());
      for (var i = 0; i < 60; i++) {
        final day = DateTime(2026, 12, 1 + i);
        final e = bank.buildDailyExam(day);
        expect(ids(e).toSet().length, examQuestionCount);
        for (final t in Topic.values) {
          expect(e.where((q) => q.topic == t).length, t.examCount);
        }
        expect(e.where((q) => q.scene != null).length, greaterThanOrEqualTo(3));
        expect(ids(other.buildDailyExam(day)), ids(e));
      }
    });

    test('ardışık 7 günde tekrar olabilecek en az sayıda', () {
      bool sign(Question q) => q.sign != null;
      bool scene(Question q) => q.sign == null && q.scene != null;
      final pools = <(bool Function(Question), int)>[
        (sign, 6),
        (scene, 3),
        ((q) => q.topic == Topic.trafik && !sign(q) && !scene(q), 14),
        for (final t in [Topic.ilkyardim, Topic.motor, Topic.adab]) ((q) => q.topic == t, t.examCount),
      ];
      for (var start = 0; start < 40; start += 3) {
        final week = [for (var d = 0; d < 7; d++) ...bank.buildDailyExam(DateTime(2026, 12, 22 + start + d))];
        for (final (inPool, n) in pools) {
          final seen = week.where(inPool).toList();
          expect(seen.length, 7 * n);
          expect(ids(seen).toSet().length, min(7 * n, bank.all.where(inPool).length));
        }
      }
    });

    test('sonuç gün koduyla saklanır, aynı gün bir kez sayılır, en iyi puan gösterilir', () async {
      final s = await store();
      final yesterday = DateTime(2026, 12, 21);
      final first = solve(s, today, 30);
      solve(s, yesterday, 45);
      final again = solve(s, today, 40);
      solve(s, today, 20);
      expect(s.dailyDone, 2);
      expect(s.bestByNo(ExamKind.gunun)[20261222], same(again));
      expect(s.previousExam(again), same(first));
      expect(s.bestByNo(ExamKind.sabit), isEmpty);
      await s.flush();
      final read = AppStore(await SharedPreferences.getInstance(), bank, clock: () => today);
      expect(read.dailyDone, 2);
      expect(read.bestByNo(ExamKind.gunun)[20261221]!.score, 90);
      expect(read.exams.first.title, '22 Aralık sınavı');
      await read.resetProgress();
      expect(read.dailyDone, 0);
    });
  });

  test('her numaralı denemede en az 3 animasyonlu soru var', () {
    for (var no = 1; no <= fixedExamCount; no++) {
      expect(bank.buildFixedExam(no).where((q) => q.scene != null).length, greaterThanOrEqualTo(3), reason: '$no');
    }
  });

  group('konu testleri', () {
    test('her soru bir testte, testler tekrarsız ve 10 soruluk', () {
      final testIds = <String>{};
      for (final t in Topic.values) {
        final covered = <String>{};
        for (final g in topicTests(bank)[t]!) {
          expect(g.key, isNot('diger'), reason: 'Başlığı olmayan alt konu: ${g.tests.first.questions.first.sub}');
          for (final (i, test) in g.tests.indexed) {
            expect(testIds.add(test.id), isTrue, reason: test.id);
            expect(test.no, i + 1);
            final q = ids(test.questions);
            expect(q.toSet().length, q.length, reason: test.id);
            expect(q.length == topicTestSize || g.tests.length == 1, isTrue, reason: test.id);
            covered.addAll(q);
          }
        }
        expect(covered, {for (final q in bank.of(t)) q.id});
      }
    });

    test('yeni soru eklenince dolmuş testler aynı kalır', () {
      List<TopicTest> tests(int n) =>
          topicTests(QuestionBank([for (var i = 1; i <= n; i++) fake('mt${'$i'.padLeft(3, '0')}')]))[Topic.motor]!
              .single
              .tests;
      final before = tests(23), after = tests(48);
      expect([for (final t in before) t.questions.length], [10, 10, 10]);
      for (var i = 0; i < 2; i++) {
        expect(after[i].id, before[i].id);
        expect(ids(after[i].questions), ids(before[i].questions));
      }
      // Dolmamış son testin kendi soruları da yerinde kalır.
      expect(ids(after[2].questions).take(3), ids(before[2].questions).take(3));
    });

    test('yıldız sınırları', () {
      expect([for (var i = 0; i <= 10; i++) testStars(i)], [0, 0, 0, 0, 0, 0, 0, 1, 1, 2, 3]);
    });

    test('en iyi sonuç saklanır ve geri okunur', () async {
      final s = await store();
      s
        ..recordTest('trafik.hiz.1', 6, 10)
        ..recordTest('trafik.hiz.1', 9, 10)
        ..recordTest('trafik.hiz.1', 7, 10)
        ..recordTest('motor.fren.1', 0, 10)
        ..recordTest('motor.motor.1', 8, 9);
      expect(s.testBest, {'trafik.hiz.1': 9, 'motor.fren.1': 0, 'motor.motor.1': 8});
      await s.flush();
      final read = AppStore(await SharedPreferences.getInstance(), bank);
      expect(read.testBest, s.testBest);
      await read.resetProgress();
      expect(read.testBest, isEmpty);
    });

    test('bu alanı olmayan eski kayıt sorunsuz okunur', () async {
      final s = await store();
      await s.flush();
      final prefs = await SharedPreferences.getInstance();
      final old = (jsonDecode(prefs.getString('state')!) as Map<String, dynamic>)
        ..remove('tests')
        ..['goal'] = 50;
      final read = await store({'state': jsonEncode(old)});
      expect(read.testBest, isEmpty);
      expect(read.dailyGoal, 50);
      expect((await SharedPreferences.getInstance()).getString('state_bozuk'), isNull);
    });
  });

  test('yedek: test sonuçları taşınır, eski yedek kabul edilir, bozuk sonuç reddedilir', () async {
    AppStore.I = await store();
    AppStore.I.recordTest('trafik.hiz.1', 9, 10);
    final text = await Backup.export();
    AppStore.I = await store();
    await Backup.restore(Backup.parse(text));
    expect(AppStore.I.testBest, {'trafik.hiz.1': 9});

    final old = jsonDecode(text) as Map<String, dynamic>;
    (old['veri'] as Map).remove('tests');
    await Backup.restore(Backup.parse(jsonEncode(old)));
    expect(AppStore.I.stats, isEmpty);

    final bad = jsonDecode(text) as Map<String, dynamic>;
    (bad['veri'] as Map)['tests'] = {'trafik.hiz.1': 11};
    expect(() => Backup.parse(jsonEncode(bad)), throwsFormatException);
  });

  testWidgets('konu testi bitince sonucu kaydedilir', (t) async {
    AppStore.I = await store();
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(800, 2400);
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
        theme: buildTheme(Brightness.light), home: const TopicTestsScreen(topic: Topic.adab)));
    final test = topicTests(bank)[Topic.adab]!.first.tests.first;
    await t.tap(find.byType(NumberTile).first);
    await t.pumpAndSettle();
    for (final (i, q) in test.questions.indexed) {
      await t.tap(find.text(q.options.first).first);
      await t.pumpAndSettle();
      await t.tap(find.text(i + 1 == test.questions.length ? 'Sonucu gör' : 'Sonraki soru'));
      await t.pumpAndSettle();
    }
    expect(AppStore.I.testBest, {test.id: 10});
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
  });
}
