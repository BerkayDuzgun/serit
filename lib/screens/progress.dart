import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/store.dart';
import '../data/bank.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final answered = s.stats.values.fold(0, (a, b) => a + b.seen);
        final correct = s.stats.values.fold(0, (a, b) => a + b.correct);
        final exams = s.exams.reversed.toList();
        final full = exams.where((e) => e.kind != ExamKind.mini).toList();
        final recent = full.take(5).toList();
        return PageWidth(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
            Text('İlerleme', style: context.t.headlineMedium),
            const SizedBox(height: 14),
            if (answered == 0)
              Panel(
                  child: Text('Soru çözdükçe başarın, son yedi günün ve sınav sonuçların burada görünür.',
                      style: context.t.bodyLarge))
            else ...[
              Text('$answered cevap verdin, %${(correct / answered * 100).round()} doğru.',
                  style: context.t.titleMedium),
              const SizedBox(height: 14),
              Panel(child: _Week(s)),
              const SizedBox(height: 24),
              Text('Ders başarısı', style: context.t.titleLarge),
              const SizedBox(height: 10),
              Panel(
                child: Column(children: [
                  for (final t in Topic.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Builder(builder: (context) {
                        final p = s.progress(t);
                        return Column(children: [
                          Row(children: [
                            Expanded(child: Text(t.title, style: context.t.bodyLarge)),
                            Text(p.seen == 0 ? 'Henüz yok' : '%${(p.accuracy * 100).round()}',
                                style: context.t.titleMedium),
                          ]),
                          const SizedBox(height: 6),
                          Bar(p.accuracy,
                              color: p.seen == 0 ? null : (p.accuracy >= .7 ? context.good : context.bad)),
                        ]);
                      }),
                    ),
                ]),
              ),
            ],
            const SizedBox(height: 24),
            Text('Deneme sınavları', style: context.t.titleLarge),
            const SizedBox(height: 10),
            if (exams.isEmpty)
              Panel(child: Text('Henüz sınav çözmedin.', style: context.t.bodyLarge))
            else ...[
              if (full.isNotEmpty) ...[
                Text(
                    full.length == 1
                        ? 'Bir deneme çözdün, puanın ${full.first.score}.'
                        : '${full.length} denemenin ${full.where((e) => e.passed).length} tanesinde geçtin. En iyi puanın ${full.map((e) => e.score).reduce(max)}, son ${recent.length} denemenin ortalaması ${(recent.fold(0, (a, e) => a + e.score) / recent.length).round()}.',
                    style: context.t.bodyLarge),
                const SizedBox(height: 12),
              ],
              Panel(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  for (final (i, e) in exams.take(20).indexed) ...[
                    if (i > 0) const Divider(),
                    ListTile(
                      title: Text(e.title, style: context.t.bodyLarge),
                      subtitle: Text('${trDate(e.time)}\n${e.correct} doğru, ${e.wrong} yanlış, ${e.blank} boş'),
                      trailing: Text('${e.score}',
                          semanticsLabel: '${e.score} puan, ${e.passed ? 'geçti' : 'kaldı'}',
                          style: context.t.titleLarge!.copyWith(color: e.passed ? context.good : context.bad)),
                    ),
                  ],
                ]),
              ),
            ],
          ]),
        );
      },
    );
  }
}

class _Week extends StatelessWidget {
  const _Week(this.s);
  final AppStore s;

  @override
  Widget build(BuildContext context) {
    const names = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    final t = s.now();
    final ds = [for (var i = 6; i >= 0; i--) DateTime(t.year, t.month, t.day - i)];
    final vals = [for (final d in ds) s.days[dayKey(d)] ?? 0];
    final top = max(s.dailyGoal, vals.reduce(max));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Son yedi gün', style: context.t.titleMedium),
      const SizedBox(height: 14),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Semantics(
              label: '${names[ds[i].weekday - 1]}, ${vals[i]} soru',
              excludeSemantics: true,
              child: Column(children: [
                Text('${vals[i]}', style: context.t.bodyMedium!.copyWith(fontSize: 13)),
                const SizedBox(height: 4),
                Container(
                  height: 4 + 88 * vals[i] / top,
                  margin: const EdgeInsets.symmetric(horizontal: 7),
                  decoration: BoxDecoration(
                      color: vals[i] == 0
                          ? context.c.surfaceContainerHighest
                          : vals[i] >= s.dailyGoal
                              ? context.good
                              : context.c.primary,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
                ),
                const SizedBox(height: 6),
                Text(names[ds[i].weekday - 1],
                    style: context.t.bodyMedium!.copyWith(fontSize: 13, color: context.c.onSurfaceVariant)),
              ]),
            ),
          ),
      ]),
      const SizedBox(height: 10),
      Text('Yeşil sütun: günlük ${s.dailyGoal} soru hedefi tamam',
          style: context.t.bodyMedium!.copyWith(fontSize: 14, color: context.c.onSurfaceVariant)),
    ]);
  }
}
