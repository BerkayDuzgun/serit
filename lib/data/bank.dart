import 'dart:math';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import 'models.dart';
import 'parser.dart';
import 'signs.dart';

class QuestionBank {
  QuestionBank(this.all) : byId = {for (final q in all) q.id: q};

  final List<Question> all;
  final Map<String, Question> byId;

  static Future<QuestionBank> load([AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    final parts = await Future.wait(Topic.values.map((t) async =>
        parseQuestions(await b.loadString('assets/sorular/${t.file}.txt'), t)));
    return QuestionBank([...parts.expand((e) => e), ...signQuestions()]);
  }

  List<Question> of(Topic t) => all.where((q) => q.topic == t).toList();

  List<Question> resolve(Iterable<String> ids) =>
      [for (final id in ids) if (byId[id] != null) byId[id]!];

  /// Resmî dağılıma uygun 50 soruluk deneme. Az görülmüş sorular öne alınır.
  List<Question> buildExam(Random r, {int Function(String id)? seenCount}) {
    final out = <Question>[];
    for (final t in const [Topic.ilkyardim, Topic.trafik, Topic.motor, Topic.adab]) {
      if (t == Topic.trafik) {
        // Trafik dersinde levha ve kavşak görselleri dengeli olsun.
        final qs = of(t);
        final sign = pick(qs.where((q) => q.sign != null), 6, r, seenCount);
        final scene = pick(qs.where((q) => q.scene != null), 3, r, seenCount);
        final rest = pick(qs.where((q) => q.sign == null && q.scene == null),
            t.examCount - sign.length - scene.length, r, seenCount);
        out.addAll([...sign, ...scene, ...rest]..shuffle(r));
      } else {
        out.addAll(pick(of(t), t.examCount, r, seenCount));
      }
    }
    return out;
  }

  static List<Question> pick(Iterable<Question> from, int n, Random r,
      [int Function(String id)? seenCount]) {
    final l = from.toList()..shuffle(r);
    if (seenCount != null) {
      final order = {for (var i = 0; i < l.length; i++) l[i].id: i};
      l.sort((a, b) {
        final c = seenCount(a.id).compareTo(seenCount(b.id));
        return c != 0 ? c : order[a.id]!.compareTo(order[b.id]!);
      });
    }
    return l.take(n).toList();
  }
}

/// Şıkların ekrandaki sırası; aynı oturumda hep aynı kalması için [seed] ile sabitlenir.
List<int> optionOrder(Question q, int seed) {
  var h = seed;
  for (final c in q.id.codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  return [0, 1, 2, 3]..shuffle(Random(h));
}

/// Her levhadan bir soru üretir; çeldiriciler aynı gruptan seçilir.
List<Question> signQuestions() {
  return [
    for (final s in trafficSigns)
      Question(
        id: 'lv_${s.id}',
        topic: Topic.trafik,
        sub: 'levha',
        text: 'Şekildeki trafik işaretinin anlamı aşağıdakilerden hangisidir?',
        sign: s.id,
        options: [s.name, ...signDistractors(s, 3)],
        explanation: s.description,
      ),
  ];
}

List<String> signDistractors(TrafficSign s, int n) {
  var h = 7;
  for (final c in s.id.codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  final r = Random(h);
  final same = trafficSigns.where((o) => o.group == s.group && o.name != s.name).toList()..shuffle(r);
  final other = trafficSigns.where((o) => o.group != s.group && o.name != s.name).toList()..shuffle(r);
  return [...same, ...other].map((e) => e.name).toSet().take(n).toList();
}
