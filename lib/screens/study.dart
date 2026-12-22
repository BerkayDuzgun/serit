import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/store.dart';
import '../data/bank.dart';
import '../data/lessons.dart';
import '../data/models.dart';
import '../data/signs.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'guide.dart';
import 'home.dart';
import 'practice.dart';

class StudyTab extends StatelessWidget {
  const StudyTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final mistakes = s.mistakes;
        final favs = s.bank.resolve(s.favorites);
        final sceneQs = s.bank.all.where((q) => q.scene != null).toList();
        Widget item(IconData i, String t, String sub, VoidCallback? f) => ListTile(
              enabled: f != null,
              onTap: f,
              leading: Icon(i),
              title: Text(t, style: context.t.titleMedium!.copyWith(color: f == null ? context.c.onSurfaceVariant : null)),
              subtitle: Text(sub),
              trailing: const Icon(Icons.chevron_right),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            );
        return PageWidth(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
            Text('Çalış', style: context.t.headlineMedium),
            const SizedBox(height: 14),
            Panel(
              padding: EdgeInsets.zero,
              child: Column(children: [
                item(
                    Icons.play_circle_outline,
                    'Animasyonlu kavşaklar',
                    '${sceneQs.length} soru: kim önce geçer?',
                    () => push(context,
                        PracticeScreen(title: 'Kavşaklar', questions: sceneQs..shuffle(Random())))),
                const Divider(indent: 56),
                item(
                    Icons.replay,
                    'Yanlışlarım',
                    mistakes.isEmpty ? 'Yanlış yaptığın sorular burada toplanır' : '${mistakes.length} soru',
                    mistakes.isEmpty
                        ? null
                        : () => push(context,
                            PracticeScreen(title: 'Yanlışlarım', questions: mistakes.take(25).toList()))),
                const Divider(indent: 56),
                item(
                    Icons.star_border,
                    'Favorilerim',
                    favs.isEmpty ? 'Yıldızladığın sorular burada toplanır' : '${favs.length} soru',
                    favs.isEmpty
                        ? null
                        : () => push(context, PracticeScreen(title: 'Favorilerim', questions: favs))),
                const Divider(indent: 56),
                item(Icons.info_outline, 'Sınav rehberi', 'Sınav günü, kimlik, puanlama, itiraz',
                    () => push(context, const GuideScreen())),
              ]),
            ),
            const SizedBox(height: 24),
            Text('Konu anlatımları', style: context.t.titleLarge),
            const SizedBox(height: 10),
            FutureBuilder(
              future: lessons,
              builder: (context, snap) {
                final all = snap.data ?? const <Lesson>[];
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final t in Topic.values) ...[
                    Padding(
                        padding: const EdgeInsets.only(top: 6, bottom: 8),
                        child: Text(t.title,
                            style: context.t.titleMedium!.copyWith(color: context.c.onSurfaceVariant))),
                    Panel(
                      padding: EdgeInsets.zero,
                      child: Column(children: [
                        for (final l in all.where((l) => l.topic == t))
                          ListTile(
                            onTap: () => push(context, LessonScreen(l)),
                            title: Text(l.title, style: context.t.bodyLarge),
                            subtitle: Text('${l.minutes} dakika'),
                            trailing: s.readLessons.contains(l.id)
                                ? Icon(Icons.check_circle, color: context.good, semanticLabel: 'Okundu')
                                : const Icon(Icons.chevron_right),
                          ),
                      ]),
                    ),
                    const SizedBox(height: 10),
                  ],
                ]);
              },
            ),
          ]),
        );
      },
    );
  }
}

class LessonScreen extends StatelessWidget {
  const LessonScreen(this.l, {super.key});
  final Lesson l;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(l.topic.title)),
        body: SafeArea(
          child: PageWidth(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
              Text(l.title, style: context.t.headlineMedium),
              for (final (type, text) in l.blocks)
                switch (type) {
                  BlockType.heading => Padding(
                      padding: const EdgeInsets.only(top: 24, bottom: 6),
                      child: Text(text, style: context.t.titleLarge)),
                  BlockType.text => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(text, style: context.t.bodyLarge)),
                  BlockType.bullet => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 11, right: 12),
                          child: Container(width: 12, height: 4, color: context.dark ? Yol.sari : context.c.primary),
                        ),
                        Expanded(child: Text(text, style: context.t.bodyLarge)),
                      ])),
                  BlockType.note => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Panel(
                          color: context.c.primaryContainer,
                          child: Text(text,
                              style: context.t.bodyLarge!.copyWith(color: context.c.onPrimaryContainer)))),
                },
              const SizedBox(height: 28),
              FilledButton(
                onPressed: () {
                  AppStore.I.markLessonRead(l.id);
                  Navigator.of(context).pop();
                  startTopic(context, l.topic);
                },
                child: const Text('Okudum, soru çöz'),
              ),
            ]),
          ),
        ),
      );
}

/// Kısa levha testi; levha sekmesinden de kullanılır.
void startSignQuiz(BuildContext context, {SignGroup? group}) {
  final s = AppStore.I;
  final pool = s.bank.all
      .where((q) => q.id.startsWith('lv_') && (group == null || signGroupOf(q.sign!) == group));
  push(context,
      PracticeScreen(title: 'Levha testi', questions: QuestionBank.pick(pool, 20, Random(), s.seenCount)));
}
