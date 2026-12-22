import 'dart:math';

import '../data/models.dart';

/// Bir dersteki durum: [seen] görülen soru, [known] son cevabı doğru olan soru, [total] tüm sorular.
class TopicProgress {
  const TopicProgress(this.seen, this.known, this.total);
  final int seen, known, total;
  double get accuracy => seen == 0 ? 0 : known / seen;
  double get coverage => total == 0 ? 0 : seen / total;

  /// Sınavda bu dersten bir soruyu doğru yapma olasılığı tahmini.
  /// Az veri varken aşırı iyimser olmamak için %25 (rastgele) ile yumuşatılır.
  double get expected {
    final a = (known + 0.25 * 6) / (seen + 6);
    final unseen = 0.25 + (a - 0.25) * 0.8;
    return coverage * a + (1 - coverage) * unseen;
  }
}

/// 50 soruda en az 35 doğru yapma olasılığı (Poisson-binom dağılımı).
double passProbability(Map<Topic, TopicProgress> p) {
  var dist = List<double>.filled(examQuestionCount + 1, 0)..[0] = 1;
  for (final t in Topic.values) {
    final pr = (p[t]?.expected ?? 0.25).clamp(0.0, 1.0);
    for (var i = 0; i < t.examCount; i++) {
      for (var k = dist.length - 1; k >= 0; k--) {
        dist[k] = dist[k] * (1 - pr) + (k > 0 ? dist[k - 1] * pr : 0);
      }
    }
  }
  return min(1, dist.skip(examPassCorrect).fold(0.0, (a, b) => a + b));
}
