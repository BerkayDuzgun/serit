import 'package:material_ui/material_ui.dart';

import '../core/ads.dart';
import '../data/guide_text.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Sınav taktikleri ve ezber kartları; kategori listesi.
class TacticsScreen extends StatelessWidget {
  const TacticsScreen({super.key});

  static IconData _icon(String id) => switch (id) {
        'once' => Icons.event_note_outlined,
        'aninda' => Icons.timer_outlined,
        'karisan' => Icons.compare_arrows,
        'kartlar' => Icons.style_outlined,
        _ => Icons.lightbulb_outline,
      };

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Sınav taktikleri')),
        body: SafeArea(
          child: PageWidth(
            child: FutureBuilder(
              future: tactics,
              builder: (context, snap) {
                if (snap.hasError) return const Center(child: Text('Taktikler açılamadı.'));
                final groups = snap.data ?? const <TacticGroup>[];
                if (groups.isEmpty) return const SizedBox.shrink();
                return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
                  _Today(groups),
                  const SizedBox(height: 16),
                  Panel(
                    padding: EdgeInsets.zero,
                    child: Column(children: [
                      for (final (i, g) in groups.indexed) ...[
                        if (i > 0) const Divider(indent: 56),
                        ListTile(
                          onTap: () => push(context, _GroupScreen(g)),
                          leading: Icon(_icon(g.id)),
                          title: Text(g.title, style: context.t.titleMedium),
                          subtitle: Text('${g.summary}\n${g.items.length} madde'),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        ),
                      ],
                    ]),
                  ),
                  const SizedBox(height: 16),
                  const InlineAd(),
                ]);
              },
            ),
          ),
        ),
      );
}

/// Her gün sıradaki taktiği gösterir.
class _Today extends StatelessWidget {
  const _Today(this.groups);
  final List<TacticGroup> groups;

  @override
  Widget build(BuildContext context) {
    final all = [
      for (final g in groups)
        for (final t in g.items)
          if (!t.card) t
    ];
    if (all.isEmpty) return const SizedBox.shrink();
    final n = DateTime.now();
    final day = DateTime.utc(n.year, n.month, n.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    final t = all[day % all.length];
    final on = context.c.onPrimaryContainer;
    return Panel(
      color: context.c.primaryContainer,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Günün taktiği', style: context.t.bodyMedium!.copyWith(color: on)),
        const SizedBox(height: 4),
        Text(t.title, style: context.t.titleLarge!.copyWith(color: on)),
        const SizedBox(height: 6),
        Text(t.body, style: context.t.bodyLarge!.copyWith(color: on)),
      ]),
    );
  }
}

class _GroupScreen extends StatelessWidget {
  const _GroupScreen(this.g);
  final TacticGroup g;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(g.title)),
        body: SafeArea(
          child: PageWidth(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: g.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final t = g.items[i];
                if (t.card) return _FlashCard(t, key: ValueKey(i));
                return Panel(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(t.title, style: context.t.titleMedium),
                    const SizedBox(height: 6),
                    Text(t.body, style: context.t.bodyLarge),
                  ]),
                );
              },
            ),
          ),
        ),
      );
}

class _FlashCard extends StatefulWidget {
  const _FlashCard(this.t, {super.key});
  final Tactic t;

  @override
  State<_FlashCard> createState() => _FlashCardState();
}

class _FlashCardState extends State<_FlashCard> with AutomaticKeepAliveClientMixin {
  bool _open = false;

  @override
  bool get wantKeepAlive => _open;

  void _toggle() {
    setState(() => _open = !_open);
    updateKeepAlive();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Semantics(
      button: true,
      child: Panel(
        onTap: _toggle,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.t.title, style: context.t.bodyLarge),
          const SizedBox(height: 8),
          _open
              ? Text(widget.t.body, style: context.t.titleLarge!.copyWith(color: context.good))
              : Text('Cevabı görmek için dokun',
                  style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
        ]),
      ),
    );
  }
}
