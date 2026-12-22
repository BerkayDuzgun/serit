import 'package:material_ui/material_ui.dart';

import '../core/ads.dart';
import '../core/store.dart';
import '../data/achievements.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    return Scaffold(
      appBar: AppBar(title: const Text('Başarılar')),
      body: SafeArea(
        child: PageWidth(
          child: ListenableBuilder(
            listenable: s,
            builder: (context, _) {
              final all = achievementStates(s);
              final earned = all.where((a) => a.earned).toList();
              // Kazanılmaya en yakın olan üstte.
              final open = all.where((a) => !a.earned).toList()..sort((a, b) => b.ratio.compareTo(a.ratio));
              return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
                RoadCard(children: [
                  Text('${all.length} rozetten ${earned.length} tanesi sende',
                      style: context.t.titleLarge!.copyWith(color: Yol.cizgi)),
                  const SizedBox(height: 14),
                  RoadProgress(earned.length / all.length),
                  if (open.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text('En yakın olan: ${open.first.badge.title}. ${open.first.badge.goal}.',
                        style: context.t.bodyMedium!.copyWith(color: Yol.cizgiSoluk)),
                  ],
                ]),
                if (earned.isNotEmpty) ...[
                  const SectionTitle('Kazandıkların'),
                  EqualGrid(count: earned.length, itemBuilder: (_, i, wide) => _BadgeTile(earned[i], wide)),
                ],
                if (open.isNotEmpty) ...[
                  const SectionTitle('Sıradakiler'),
                  EqualGrid(count: open.length, itemBuilder: (_, i, wide) => _BadgeTile(open[i], wide)),
                ],
                const SizedBox(height: 16),
                const InlineAd(),
              ]);
            },
          ),
        ),
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  const _BadgeTile(this.a, this.wide);
  final AchievementState a;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final b = a.badge;
    final glyph = SignGlyph(b.icon, shape: b.shape, color: b.color, size: 52, faded: !a.earned);
    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(b.title, style: context.t.titleMedium!.copyWith(fontSize: 17)),
      const SizedBox(height: 2),
      Text(b.goal, style: context.soft.copyWith(fontSize: 14, height: 1.3)),
      const SizedBox(height: 8),
      if (a.earned)
        Row(children: [
          Icon(Icons.check_circle, size: 18, color: context.good),
          const SizedBox(width: 6),
          Expanded(child: Text('Kazanıldı', style: context.t.labelLarge!.copyWith(fontSize: 14))),
        ])
      else ...[
        Bar(a.ratio),
        const SizedBox(height: 4),
        Text('${a.current} / ${b.target}', style: context.soft.copyWith(fontSize: 14)),
      ],
    ]);
    return MergeSemantics(
      child: Panel(
        padding: const EdgeInsets.all(14),
        child: wide
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                glyph,
                const SizedBox(width: 14),
                Expanded(child: text),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                glyph,
                const SizedBox(height: 10),
                text,
              ]),
      ),
    );
  }
}
