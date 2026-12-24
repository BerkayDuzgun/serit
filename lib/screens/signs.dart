import 'package:material_ui/material_ui.dart';

import '../core/fold.dart';
import '../core/store.dart';
import '../data/lights.dart';
import '../data/models.dart';
import '../data/signs.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/speak_button.dart';
import 'practice.dart';
import 'sign_rush.dart';
import 'study.dart';

class SignsTab extends StatefulWidget {
  const SignsTab({super.key});
  @override
  State<SignsTab> createState() => _SignsTabState();
}

class _SignsTabState extends State<SignsTab> {
  SignGroup? group;
  bool lights = false;
  String query = '';

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: AppStore.I, builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    final words = searchWords(query);
    final known = AppStore.I.knownSigns;
    final list = trafficSigns
        .where((s) => (group == null || s.group == group) && matchesAll(foldTr('${s.name} ${s.description}'), words))
        .toList();
    final ls = dashLights.where((l) => matchesAll(foldTr('${l.name} ${l.description}'), words)).toList();
    return PageWidth(
      child: CustomScrollView(slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          sliver: SliverList.list(children: [
            Text('Levhalar ve göstergeler', style: context.t.headlineMedium),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                hintText: 'Ara: viraj, park, hız',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: context.c.surfaceContainerLowest,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 4, children: [
              ChoiceChip(
                  label: const Text('Tümü'),
                  selected: !lights && group == null,
                  onSelected: (_) => setState(() => (group = null, lights = false))),
              for (final g in SignGroup.values)
                ChoiceChip(
                    label: Text(g.title),
                    selected: !lights && group == g,
                    onSelected: (_) => setState(() => (group = g, lights = false))),
              ChoiceChip(
                  label: const Text('Araç göstergeleri'),
                  selected: lights,
                  onSelected: (_) => setState(() => lights = true)),
            ]),
            const SizedBox(height: 12),
            if (!lights) ...[
              if (words.isEmpty) ...[
                _Memorized(group: group),
                const SizedBox(height: 12),
              ],
              Row(children: [
                Expanded(
                    child: FilledButton(
                        onPressed: () => startSignQuiz(context, group: group), child: const Text('Test çöz'))),
                const SizedBox(width: 12),
                Expanded(
                    child: OutlinedButton(
                        onPressed: list.isEmpty ? null : () => push(context, FlashCards(list)),
                        child: const Text('Kartlarla ezberle'))),
              ]),
              if (words.isEmpty && group == null) ...[
                const SizedBox(height: 12),
                _SignOfDay(signOfDay(AppStore.I.now())),
                const SizedBox(height: 12),
                Panel(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: const Icon(Icons.bolt),
                    title: Text('Levha turu', style: context.t.titleMedium),
                    subtitle: const Text('Bir dakikada kaç levha tanırsın?'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => push(context, const SignRushScreen()),
                  ),
                ),
                const SizedBox(height: 12),
                Panel(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: const Icon(Icons.compare_arrows),
                    title: Text('Karıştırılan levhalar', style: context.t.titleMedium),
                    subtitle: Text('${confusedSigns.length} benzer çift ve farkları'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => push(context, const ConfusedSignsScreen()),
                  ),
                ),
              ],
            ],
          ]),
        ),
        if (lights) ...[
          if (ls.isEmpty) const _NoMatch('Bu aramayla eşleşen gösterge yok.'),
          for (final level in LightLevel.values) ..._lightSection(context, level, ls),
        ] else ...[
          if (list.isEmpty) const _NoMatch('Bu aramayla eşleşen levha yok.'),
          for (final g in SignGroup.values) ..._signSection(context, g, list, known, showKnown: words.isEmpty),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ]),
    );
  }

  List<Widget> _lightSection(BuildContext context, LightLevel level, List<DashLight> all) {
    final list = all.where((l) => l.level == level).toList();
    if (list.isEmpty) return const [];
    return [
      _SectionHeader(level.title, '${list.length} gösterge'),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.separated(
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) => Panel(
            child: Row(children: [
              LightImage(list[i].id, size: 44, label: list[i].name),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(list[i].name, style: context.t.titleMedium),
                const SizedBox(height: 2),
                Text(list[i].description, style: context.t.bodyMedium),
              ])),
            ]),
          ),
        ),
      ),
    ];
  }

  List<Widget> _signSection(BuildContext context, SignGroup g, List<TrafficSign> all, Set<String> known,
      {required bool showKnown}) {
    final list = all.where((s) => s.group == g).toList();
    if (list.isEmpty) return const [];
    final learned = list.where((s) => known.contains(s.id)).length;
    return [
      _SectionHeader(g.title,
          showKnown && learned > 0 ? '${list.length} levha, $learned ezberlendi' : '${list.length} levha'),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              mainAxisExtent: 124 + MediaQuery.textScalerOf(context).scale(64),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10),
          itemCount: list.length,
          itemBuilder: (_, i) => Panel(
            padding: const EdgeInsets.all(12),
            onTap: () => showSignDetail(context, list[i]),
            child: Stack(fit: StackFit.expand, children: [
              Column(children: [
                SignImage(list[i].id, size: 92, label: list[i].name),
                const SizedBox(height: 8),
                Expanded(
                    child: Text(list[i].name,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: context.t.bodyMedium!.copyWith(height: 1.25, fontWeight: FontWeight.w500))),
              ]),
              if (known.contains(list[i].id))
                Positioned(
                    top: 0,
                    right: 0,
                    child: Icon(Icons.check_circle, size: 20, color: context.good, semanticLabel: 'Ezberlendi')),
            ]),
          ),
        ),
      ),
    ];
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title, this.count);
  final String title, count;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Semantics(header: true, child: Text(title, style: context.t.titleLarge)),
            Text(count, style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
          ]),
        ),
      );
}

class _NoMatch extends StatelessWidget {
  const _NoMatch(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
      child: Padding(padding: const EdgeInsets.all(32), child: Text(text, textAlign: TextAlign.center)));
}

/// Seçili gruptaki ezber ilerlemesi.
class _Memorized extends StatelessWidget {
  const _Memorized({required this.group});
  final SignGroup? group;

  @override
  Widget build(BuildContext context) {
    final all = trafficSigns.where((s) => group == null || s.group == group);
    final n = all.length, k = all.where((s) => AppStore.I.knownSigns.contains(s.id)).length;
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$n levhadan $k tanesini ezberledin', style: context.t.titleMedium),
        const SizedBox(height: 10),
        Bar(k / n, color: context.good),
        const SizedBox(height: 8),
        Text(
            k == n
                ? 'Hepsi tamam. Ara sıra test çözerek tazele.'
                : 'Kartlarda "Biliyordum" dediğin levhalar buraya eklenir.',
            style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
      ]),
    );
  }
}

class _SignOfDay extends StatelessWidget {
  const _SignOfDay(this.s);
  final TrafficSign s;

  @override
  Widget build(BuildContext context) => Panel(
        onTap: () => showSignDetail(context, s),
        child: Row(children: [
          SignImage(s.id, size: 72, label: s.name),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Günün levhası',
                  style: context.t.bodyMedium!.copyWith(fontWeight: FontWeight.w600, color: context.c.primary)),
              Text(s.name, style: context.t.titleMedium),
              const SizedBox(height: 2),
              Text(s.description, style: context.t.bodyMedium),
            ]),
          ),
        ]),
      );
}

/// Levhanın büyük görseli, anlamı ve ezber düğmesi.
void showSignDetail(BuildContext context, TrafficSign s) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
          child: SizedBox(
            width: double.infinity,
            child: Column(children: [
              SignImage(s.id, size: 180, label: s.name),
              const SizedBox(height: 16),
              Text(s.name, style: context.t.titleLarge, textAlign: TextAlign.center),
              Text('${s.group.title}, ${s.id}',
                  style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
              const SizedBox(height: 10),
              Text(s.description, style: context.t.bodyLarge, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              SpeakButton(text: '${s.name}. ${s.description}'),
              const SizedBox(height: 8),
              ListenableBuilder(
                listenable: AppStore.I,
                builder: (_, _) {
                  final known = AppStore.I.knownSigns.contains(s.id);
                  return SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => AppStore.I.setSignKnown(s.id, !known),
                      icon: Icon(known ? Icons.check_circle : Icons.check_circle_outline,
                          color: known ? context.good : null),
                      label: Text(known ? 'Ezberlendi' : 'Ezberledim'),
                    ),
                  );
                },
              ),
            ]),
          ),
        ),
      ),
    );

/// Birbirine benzeyen levhalar yan yana, aralarındaki farkla.
class ConfusedSignsScreen extends StatelessWidget {
  const ConfusedSignsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Karıştırılan levhalar')),
        body: SafeArea(
          child: PageWidth(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: confusedSigns.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) => i < confusedSigns.length
                  ? _PairCard(confusedSigns[i])
                  : FilledButton(onPressed: () => _quiz(context), child: const Text('Bu levhalardan test çöz')),
            ),
          ),
        ),
      );

  void _quiz(BuildContext context) {
    final ids = {for (final p in confusedSigns) ...['lv_${p.a}', 'lv_${p.b}']};
    final questions = AppStore.I.bank.resolve(ids)..shuffle();
    push(context, PracticeScreen(title: 'Karıştırılan levhalar', questions: questions.take(20).toList()));
  }
}

class _PairCard extends StatelessWidget {
  const _PairCard(this.pair);
  final SignPair pair;

  @override
  Widget build(BuildContext context) {
    Widget side(String id) {
      final s = trafficSigns.firstWhere((e) => e.id == id);
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => showSignDetail(context, s),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(children: [
              SignImage(s.id, size: 96, label: s.name),
              const SizedBox(height: 8),
              Text(s.name,
                  textAlign: TextAlign.center,
                  style: context.t.bodyMedium!.copyWith(height: 1.25, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
      );
    }

    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          side(pair.a),
          const SizedBox(width: 12),
          side(pair.b),
        ]),
        const SizedBox(height: 8),
        Text(pair.text, style: context.t.bodyLarge),
      ]),
    );
  }
}

/// Biliyorum / bilmiyorum kartları. Bilinmeyenler destenin sonuna döner.
class FlashCards extends StatefulWidget {
  const FlashCards(this.signs, {super.key});
  final List<TrafficSign> signs;
  @override
  State<FlashCards> createState() => _FlashCardsState();
}

class _FlashCardsState extends State<FlashCards> {
  late final List<TrafficSign> deck = () {
    final l = List.of(widget.signs)..shuffle();
    final known = AppStore.I.knownSigns;
    // Önce henüz bilinmeyenler.
    return [...l.where((s) => !known.contains(s.id)), ...l.where((s) => known.contains(s.id))];
  }();
  late final int total = deck.length;
  int learned = 0;
  bool open = false;

  void _answer(bool known) {
    final s = deck.first;
    AppStore.I.setSignKnown(s.id, known);
    setState(() {
      deck.removeAt(0);
      known ? learned++ : deck.add(s);
      open = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(deck.isEmpty ? 'Kartlar' : 'Kalan ${deck.length}')),
      body: SafeArea(
        child: PageWidth(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: deck.isEmpty
                ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('$total kartın hepsini bildin', style: context.t.headlineMedium, textAlign: TextAlign.center),
                    const SizedBox(height: 20),
                    FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Levhalara dön')),
                  ])
                : Column(children: [
                    Bar(learned / total),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Panel(
                        onTap: () => setState(() => open = !open),
                        child: Center(
                          child: SingleChildScrollView(
                            child: Column(children: [
                              SignImage(deck.first.id, size: 200, label: open ? deck.first.name : null),
                              const SizedBox(height: 24),
                              if (open) ...[
                                Text(deck.first.name, style: context.t.headlineMedium, textAlign: TextAlign.center),
                                const SizedBox(height: 8),
                                Text(deck.first.description, style: context.t.bodyLarge, textAlign: TextAlign.center),
                              ] else
                                Text('Anlamını düşün, sonra karta dokun',
                                    style: context.t.bodyLarge!.copyWith(color: context.c.onSurfaceVariant)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (open)
                      Row(children: [
                        Expanded(
                            child: OutlinedButton(onPressed: () => _answer(false), child: const Text('Bilmiyordum'))),
                        const SizedBox(width: 12),
                        Expanded(child: FilledButton(onPressed: () => _answer(true), child: const Text('Biliyordum'))),
                      ])
                    else
                      SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                              onPressed: () => setState(() => open = true), child: const Text('Anlamını göster'))),
                  ]),
          ),
        ),
      ),
    );
  }
}
