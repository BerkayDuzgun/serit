import 'package:material_ui/material_ui.dart';

import '../core/ads.dart';
import '../core/store.dart';
import '../data/models.dart';
import '../data/topic_tests.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'exam_list.dart';
import 'practice.dart';

/// Konu testleri. [topic] verilmezse dersler, verilirse o dersin testleri listelenir.
class TopicTestsScreen extends StatelessWidget {
  const TopicTestsScreen({super.key, this.topic});
  final Topic? topic;

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    final t = topic;
    final all = topicTests(s.bank);
    return Scaffold(
      appBar: AppBar(title: Text(t == null ? 'Konu testleri' : '${t.title} testleri')),
      body: SafeArea(
        child: PageWidth(
          child: ListenableBuilder(
            listenable: s,
            builder: (context, _) => t == null ? _topics(context, all) : _tests(context, all[t]!),
          ),
        ),
      ),
    );
  }

  Widget _topics(BuildContext context, Map<Topic, List<TestGroup>> all) =>
      ListView(padding: const EdgeInsets.all(16), children: [
        Text('Bütün sorular konularına göre $topicTestSize soruluk testlere bölündü.', style: context.t.bodyLarge),
        const SizedBox(height: 14),
        for (final t in Topic.values) ...[
          _TopicPanel(t, all[t]!),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 12),
        const InlineAd(),
      ]);

  Widget _tests(BuildContext context, List<TestGroup> groups) => ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: groups.length + 2,
        itemBuilder: (context, i) {
          if (i == 0) return _Header(groups);
          if (i == groups.length + 1) return const InlineAd();
          return Padding(padding: const EdgeInsets.only(bottom: 20), child: _Group(groups[i - 1]));
        },
      );
}

/// Bir dersin testlerindeki ilerleme.
({int done, int total, int stars}) _progress(List<TestGroup> groups) {
  final best = AppStore.I.testBest;
  var done = 0, total = 0, stars = 0;
  for (final g in groups) {
    for (final t in g.tests) {
      total++;
      final b = best[t.id];
      if (b == null) continue;
      done++;
      stars += testStars(b);
    }
  }
  return (done: done, total: total, stars: stars);
}

class _TopicPanel extends StatelessWidget {
  const _TopicPanel(this.topic, this.groups);
  final Topic topic;
  final List<TestGroup> groups;

  @override
  Widget build(BuildContext context) {
    final p = _progress(groups);
    return Panel(
      onTap: () => push(context, TopicTestsScreen(topic: topic)),
      child: Row(children: [
        Icon(topicIcon(topic), color: context.c.primary, size: 28),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(topic.title, style: context.t.titleMedium),
            const SizedBox(height: 8),
            Bar(p.total == 0 ? 0 : p.done / p.total, height: 6),
            const SizedBox(height: 6),
            Text('${p.done} / ${p.total} test çözüldü, ${p.stars} yıldız',
                style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
          ]),
        ),
        const SizedBox(width: 8),
        const Icon(Icons.chevron_right),
      ]),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.groups);
  final List<TestGroup> groups;

  @override
  Widget build(BuildContext context) {
    final p = _progress(groups);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${p.done} / ${p.total} test çözüldü, ${p.stars} yıldız', style: context.t.titleMedium),
        const SizedBox(height: 8),
        Bar(p.total == 0 ? 0 : p.done / p.total),
        const SizedBox(height: 10),
        Text('7 doğru bir, 9 doğru iki, 10 doğru üç yıldız kazandırır. En iyi sonucun saklanır.',
            style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
      ]),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.group);
  final TestGroup group;

  @override
  Widget build(BuildContext context) {
    final best = AppStore.I.testBest;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(group.title, style: context.t.titleLarge),
      const SizedBox(height: 10),
      SizedBox(
        width: double.infinity,
        child: Panel(
          child: TileGrid(children: [
            for (final t in group.tests) _tile(context, t, best[t.id]),
          ]),
        ),
      ),
    ]);
  }

  Widget _tile(BuildContext context, TopicTest t, int? best) {
    final stars = best == null ? 0 : testStars(best);
    return NumberTile(
      no: t.no,
      label: best == null
          ? '${group.title}, test ${t.no}, henüz çözmedin'
          : '${group.title}, test ${t.no}, en iyi sonucun 10 üzerinden $best, $stars yıldız',
      passed: best == null ? null : stars > 0,
      onTap: () => push(
        context,
        PracticeScreen(
          title: '${group.title} ${t.no}',
          questions: t.questions,
          onFinished: (correct, total) => AppStore.I.recordTest(t.id, correct, total),
        ),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 1; i <= 3; i++)
          Icon(i <= stars ? Icons.star : Icons.star_border,
              size: 16, color: i <= stars ? const Color(0xFFE0A100) : context.c.onSurfaceVariant),
      ]),
    );
  }
}
