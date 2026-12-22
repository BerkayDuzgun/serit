import 'dart:math';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import 'models.dart';
import 'parser.dart';
import 'signs.dart';

/// Sınavda derslerin geliş sırası.
const examTopicOrder = [Topic.ilkyardim, Topic.trafik, Topic.motor, Topic.adab];

const fixedExamCount = 10;

/// Verilen soru sayısında geçmek için gereken doğru sayısı (%70, yukarı yuvarlanır).
int passCorrectFor(int total) => (total * 7 + 9) ~/ 10;

enum ExamKind {
  yeni('Karışık deneme', examDuration,
      {Topic.ilkyardim: 12, Topic.trafik: 23, Topic.motor: 9, Topic.adab: 6}),
  sabit('Deneme', examDuration,
      {Topic.ilkyardim: 12, Topic.trafik: 23, Topic.motor: 9, Topic.adab: 6}),
  mini('Mini sınav', Duration(minutes: 18),
      {Topic.ilkyardim: 5, Topic.trafik: 9, Topic.motor: 4, Topic.adab: 2});

  const ExamKind(this.title, this.duration, this.counts);
  final String title;
  final Duration duration;
  final Map<Topic, int> counts;

  int get total => counts.values.fold(0, (a, b) => a + b);

  /// Ekranda görünen ad: "Deneme 3", "Mini sınav" gibi.
  String label(int? no) => this == sabit && no != null ? '$title $no' : title;

  static ExamKind parse(Object? name) => values.asNameMap()[name] ?? yeni;
}

class QuestionBank {
  QuestionBank(this.all) : byId = {for (final q in all) q.id: q};

  final List<Question> all;
  final Map<String, Question> byId;

  static Future<QuestionBank> load([AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    final parts = await Future.wait([
      for (final t in Topic.values)
        for (final f in t.files)
          b.loadString('assets/sorular/$f.txt').then((s) => parseQuestions(s, t)),
    ]);
    return QuestionBank([...parts.expand((e) => e), ...signQuestions()]);
  }

  List<Question> of(Topic t) => all.where((q) => q.topic == t).toList();

  List<Question> resolve(Iterable<String> ids) =>
      [for (final id in ids) if (byId[id] != null) byId[id]!];

  /// Resmî dağılıma uygun 50 soruluk deneme. Az görülmüş sorular öne alınır.
  List<Question> buildExam(Random r, {int Function(String id)? seenCount}) =>
      _build(ExamKind.yeni, r, seenCount, signs: 6, scenes: 3);

  /// 20 soruluk kısa sınav; ders oranları gerçek sınava yakındır.
  List<Question> buildMiniExam(Random r, {int Function(String id)? seenCount}) =>
      _build(ExamKind.mini, r, seenCount, signs: 2, scenes: 1);

  List<Question> _build(ExamKind kind, Random r, int Function(String id)? seenCount,
      {required int signs, required int scenes}) {
    final out = <Question>[];
    for (final t in examTopicOrder) {
      final n = kind.counts[t]!;
      if (t == Topic.trafik) {
        // Trafik dersinde levha ve kavşak görselleri dengeli olsun.
        final qs = of(t);
        final sign = pick(qs.where((q) => q.sign != null), signs, r, seenCount);
        final scene = pick(qs.where((q) => q.sign == null && q.scene != null), scenes, r, seenCount);
        final rest = pick(qs.where((q) => q.sign == null && q.scene == null),
            n - sign.length - scene.length, r, seenCount);
        out.addAll([...sign, ...scene, ...rest]..shuffle(r));
      } else {
        out.addAll(pick(of(t), n, r, seenCount));
      }
    }
    return out;
  }

  late final List<List<Question>> _fixed = _buildFixed();

  /// Numaralı sabit deneme; [no] 1 ile [fixedExamCount] arasındadır.
  ///
  /// Aynı banka her cihazda aynı denemeleri verir. Bir dersin havuzu on denemeye yetecek
  /// büyüklüğe ulaştıktan sonra, daha büyük numarayla eklenen sorular denemeleri değiştirmez.
  List<Question> buildFixedExam(int no) => _fixed[no - 1];

  List<List<Question>> _buildFixed() {
    final exams = List.generate(fixedExamCount, (_) => <Question>[]);
    for (final t in examTopicOrder) {
      final qs = of(t);
      final n = ExamKind.sabit.counts[t]!;
      if (t == Topic.trafik) {
        final signs = qs.where((q) => q.sign != null).toList()..sort(_byKey(0));
        final scenes = qs.where((q) => q.sign == null && q.scene != null).toList()..sort(_byId);
        final rest = qs.where((q) => q.sign == null && q.scene == null).toList()..sort(_byId);
        final signCount = min(6, signs.length), sceneCount = min(2, scenes.length);
        final a = _deal(signs, signCount);
        final b = _deal(scenes, sceneCount);
        final c = _deal(rest, n - signCount - sceneCount);
        for (var i = 0; i < fixedExamCount; i++) {
          exams[i].addAll([...a[i], ...b[i], ...c[i]]..sort(_byKey(100 + i)));
        }
      } else {
        final d = _deal(qs..sort(_byId), n);
        for (var i = 0; i < fixedExamCount; i++) {
          exams[i].addAll(d[i]);
        }
      }
    }
    return [for (final e in exams) List.unmodifiable(e)];
  }

  /// Havuzu denemelere dağıtır. Her soru, diğerleri de aynı sayıda kullanılmadan tekrar edilmez.
  static List<List<Question>> _deal(List<Question> ordered, int n) {
    final pool = ordered.take(n * fixedExamCount).toList();
    final used = {for (final q in pool) q.id: 0};
    return List.generate(fixedExamCount, (_) {
      pool.sort((a, b) {
        final u = used[a.id]!;
        final c = u.compareTo(used[b.id]!);
        return c != 0 ? c : _byKey(u)(a, b);
      });
      final picked = pool.take(n).toList();
      for (final q in picked) {
        used[q.id] = used[q.id]! + 1;
      }
      return picked;
    });
  }

  static int _byId(Question a, Question b) {
    final c = a.id.length.compareTo(b.id.length);
    return c != 0 ? c : a.id.compareTo(b.id);
  }

  static int Function(Question, Question) _byKey(int salt) => (a, b) {
        final c = _key(a.id, salt).compareTo(_key(b.id, salt));
        return c != 0 ? c : _byId(a, b);
      };

  /// Sürümden sürüme değişmeyen karıştırma anahtarı (Random'ın dizisi SDK ile değişebilir).
  static int _key(String id, int salt) {
    var h = 17 + salt * 7919;
    for (final c in id.codeUnits) {
      h = (h * 31 + c) & 0x3fffffff;
    }
    for (var i = 0; i < 3; i++) {
      h = ((h + 1) * 48271) % 2147483647;
      h ^= h >> 15;
    }
    return h;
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

/// Aynı anda ikisi de doğru sayılabilecek levha adları birbirine şık olmaz:
/// "Kamp yeri" ile "Karavanlı kamp yeri" gibi biri ötekini kapsayanlar ve [_overlap] çiftleri.
bool signsOverlap(TrafficSign a, TrafficSign b) {
  String low(String s) => s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
  final x = low(a.name), y = low(b.name);
  return x.contains(y) || y.contains(x) || _overlap.any((p) => p.contains(a.id) && p.contains(b.id));
}

const _overlap = [
  {'T-33a', 'T-1b', 'T-2b'},
  {'B-16', 'B-16b'},
  {'T-22a', 'T-22d', 'T-22e'},
];

List<String> signDistractors(TrafficSign s, int n) {
  var h = 7;
  for (final c in s.id.codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  final r = Random(h);
  final usable = trafficSigns.where((o) => !signsOverlap(s, o));
  final same = usable.where((o) => o.group == s.group).toList()..shuffle(r);
  final other = usable.where((o) => o.group != s.group).toList()..shuffle(r);
  return [...same, ...other].map((e) => e.name).toSet().take(n).toList();
}
