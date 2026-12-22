import 'package:material_ui/material_ui.dart';

import '../core/store.dart';
import '../data/lights.dart';
import '../data/models.dart';
import '../data/signs.dart';
import '../theme.dart';
import '../widgets/common.dart';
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

  String _fold(String s) => s
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .replaceAll('ı', 'i')
      .replaceAll('ş', 's')
      .replaceAll('ğ', 'g')
      .replaceAll('ü', 'u')
      .replaceAll('ö', 'o')
      .replaceAll('ç', 'c');

  @override
  Widget build(BuildContext context) {
    final f = _fold(query.trim());
    final list = trafficSigns
        .where((s) => (group == null || s.group == group) && (f.isEmpty || _fold('${s.name} ${s.description}').contains(f)))
        .toList();
    final ls = dashLights.where((l) => f.isEmpty || _fold('${l.name} ${l.description}').contains(f)).toList();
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
            if (!lights)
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
          ]),
        ),
        if (lights)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            sliver: SliverList.separated(
              itemCount: ls.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => Panel(
                child: Row(children: [
                  LightImage(ls[i].id, size: 44, label: ls[i].name),
                  const SizedBox(width: 14),
                  Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(ls[i].name, style: context.t.titleMedium),
                    Text(ls[i].level.title,
                        style: context.t.bodyMedium!.copyWith(fontWeight: FontWeight.w600, color: context.c.onSurfaceVariant)),
                    const SizedBox(height: 2),
                    Text(ls[i].description, style: context.t.bodyMedium),
                  ])),
                ]),
              ),
            ),
          )
        else if (list.isEmpty)
          const SliverToBoxAdapter(
              child: Padding(padding: EdgeInsets.all(32), child: Text('Bu aramayla eşleşen levha yok.', textAlign: TextAlign.center)))
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 200,
                  mainAxisExtent: 124 + MediaQuery.textScalerOf(context).scale(64),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10),
              itemCount: list.length,
              itemBuilder: (_, i) => Panel(
                padding: const EdgeInsets.all(12),
                onTap: () => _detail(context, list[i]),
                child: Column(children: [
                  SignImage(list[i].id, size: 92, label: list[i].name),
                  const SizedBox(height: 8),
                  Expanded(
                      child: Text(list[i].name,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: context.t.bodyMedium!.copyWith(height: 1.25, fontWeight: FontWeight.w500))),
                ]),
              ),
            ),
          ),
      ]),
    );
  }

  void _detail(BuildContext context, TrafficSign s) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => SafeArea(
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
              ]),
            ),
          ),
        ),
      );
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
