import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/store.dart';
import '../data/bank.dart';
import '../data/lessons.dart';
import '../data/models.dart';
import '../data/signs.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/lesson_body.dart';
import '../widgets/speak_button.dart';
import 'driving.dart';
import 'guide.dart';
import 'home.dart';
import 'practice.dart';
import 'tactics.dart';
import 'topic_tests.dart';

/// Konu anlatımının kapsadığı alt konulardaki sorular.
List<Question> lessonQuestions(QuestionBank bank, Lesson l) =>
    bank.all.where((q) => q.topic == l.topic && l.subs.contains(q.sub)).toList();

void startLesson(BuildContext context, Lesson l) {
  final s = AppStore.I;
  push(
      context,
      PracticeScreen(
          title: l.title,
          questions: QuestionBank.pick(lessonQuestions(s.bank, l), 15, Random(), s.seenCount)));
}

class StudyTab extends StatefulWidget {
  const StudyTab({super.key});
  @override
  State<StudyTab> createState() => _StudyTabState();
}

class _StudyTabState extends State<StudyTab> {
  Topic topic = Topic.trafik;

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final mistakes = s.mistakes;
        final due = s.dueMistakes.length;
        final favs = s.bank.resolve(s.favorites);
        return PageWidth(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
            Text('Çalış', style: context.t.headlineMedium),
            const SizedBox(height: 14),
            EqualGrid(
              count: 2,
              itemBuilder: (context, i, wide) => i == 0
                  ? FeatureTile(
                      wide: wide,
                      glyph: SignGlyph(Icons.replay,
                          shape: GlyphShape.sekizgen, color: Yol.kirmizi, faded: mistakes.isEmpty),
                      title: 'Yanlışlarım',
                      subtitle: mistakes.isEmpty ? 'Yanlışların burada toplanır' : '${mistakes.length} soru',
                      badge: due == 0 ? null : '$due hazır',
                      onTap: () => startMistakes(context),
                    )
                  : FeatureTile(
                      wide: wide,
                      glyph: SignGlyph(Icons.star,
                          shape: GlyphShape.baklava, color: Yol.sari, faded: favs.isEmpty),
                      title: 'Favorilerim',
                      subtitle: favs.isEmpty ? 'Yıldızladıkların burada toplanır' : '${favs.length} soru',
                      onTap: () => push(context, PracticeScreen(title: 'Favorilerim', questions: favs)),
                    ),
            ),
            const SectionTitle('Önce öğren, sonra çöz',
                note: 'Ders seç. Her konuda kısa anlatımı oku, ardından o konunun sorularını çöz.'),
            EqualGrid(
              count: Topic.values.length,
              itemBuilder: (context, i, wide) {
                final t = Topic.values[i];
                return _TopicChoice(t, selected: t == topic, onTap: () => setState(() => topic = t));
              },
            ),
            const SizedBox(height: 12),
            FutureBuilder(
              future: lessons,
              builder: (context, snap) => _LessonRoad(
                [for (final l in snap.data ?? const <Lesson>[]) if (l.topic == topic) l],
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Yol.ders(topic), foregroundColor: Colors.white),
              onPressed: () => push(context, TopicTestsScreen(topic: topic)),
              child: Text('${topic.title} testleri', textAlign: TextAlign.center),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => startTopic(context, topic),
              child: const Text('Bu dersten 20 karışık soru', textAlign: TextAlign.center),
            ),
            const SectionTitle('Sınav günü için'),
            Panel(
              padding: EdgeInsets.zero,
              child: Column(children: [
                LinkRow(
                  glyph: const SignGlyph(Icons.info_outline, shape: GlyphShape.dikdortgen),
                  title: 'Sınav rehberi',
                  subtitle: 'Sınav günü, kimlik, puanlama, itiraz',
                  onTap: () => push(context, const GuideScreen()),
                ),
                const Divider(),
                LinkRow(
                  glyph: const SignGlyph(Icons.lightbulb_outline, color: Color(0xFF007F66)),
                  title: 'Taktikler',
                  subtitle: 'Sınav öncesi ve sınav anı',
                  onTap: () => push(context, const TacticsScreen()),
                ),
                const Divider(),
                LinkRow(
                  glyph: const SignGlyph(Icons.directions_car,
                      shape: GlyphShape.dikdortgen, color: Color(0xFFA85510)),
                  title: 'Direksiyon sınavı',
                  subtitle: 'Uygulama sınavına hazırlık',
                  onTap: () => push(context, const DrivingScreen()),
                ),
              ]),
            ),
          ]),
        );
      },
    );
  }
}

/// Ders seçimi; seçili ders dolu bir yön levhası gibi görünür.
class _TopicChoice extends StatelessWidget {
  const _TopicChoice(this.t, {required this.selected, required this.onTap});
  final Topic t;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: LevhaPlate(
          color: selected ? Yol.ders(t) : context.c.surfaceContainerLowest,
          borderColor: selected ? Colors.white : context.c.outline,
          onTap: onTap,
          child: Align(
            alignment: Alignment.centerLeft,
            heightFactor: 1,
            child: Row(children: [
              Icon(topicIcon(t), size: 22, color: selected ? Colors.white : context.ders(t)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(t.title,
                    style: context.t.titleMedium!
                        .copyWith(fontSize: 17, color: selected ? Colors.white : context.c.onSurface)),
              ),
            ]),
          ),
        ),
      );
}

/// Dersin konuları bir yol boyunca dizilir. Okunan ve soruları bilinen konu tamamlanmış sayılır.
class _LessonRoad extends StatelessWidget {
  const _LessonRoad(this.list);
  final List<Lesson> list;

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(children: [
        for (final (i, l) in list.indexed) ...[
          _Stop(l, i + 1, lessonQuestions(s.bank, l), s.readLessons.contains(l.id), i == list.length - 1),
        ],
      ]),
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop(this.l, this.no, this.questions, this.read, this.last);
  final Lesson l;
  final int no;
  final List<Question> questions;
  final bool read, last;

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    final known = questions.where((q) => s.stats[q.id]?.last ?? false).length;
    final ratio = questions.isEmpty ? 0.0 : known / questions.length;
    final done = read && ratio >= .7;
    void open() => push(context, LessonScreen(l));
    const style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(64, 48)),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 16)),
    );
    final strong = style.copyWith(
      backgroundColor: WidgetStatePropertyAll(Yol.ders(l.topic)),
      foregroundColor: const WidgetStatePropertyAll(Colors.white),
    );
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 48,
          child: CustomPaint(
            painter: _RoadStrip(done),
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? Yol.dogru : (read ? Yol.ders(l.topic) : Yol.asfalt),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: done
                      ? const Icon(Icons.check, size: 18, color: Colors.white, semanticLabel: 'Tamamlandı')
                      : ExcludeSemantics(
                          child: Text('$no',
                              textScaler: TextScaler.noScaling,
                              style: context.t.titleMedium!.copyWith(fontSize: 14, height: 1, color: Colors.white)),
                        ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 14, 14, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              InkWell(
                excludeFromSemantics: true,
                onTap: open,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(l.title, style: context.t.titleMedium),
                  const SizedBox(height: 3),
                  Text('${l.minutes} dk okuma, ${questions.length} sorudan $known tanesi tamam',
                      style: context.soft.copyWith(fontSize: 14)),
                  const SizedBox(height: 8),
                  Bar(ratio, color: context.ders(l.topic), height: 6),
                ]),
              ),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                if (read)
                  OutlinedButton.icon(
                    style: style,
                    onPressed: open,
                    icon: Icon(Icons.check, size: 18, color: context.good, semanticLabel: 'Okundu'),
                    label: const Text('Öğren'),
                  )
                else
                  FilledButton(style: strong, onPressed: open, child: const Text('Öğren')),
                if (read)
                  FilledButton(style: strong, onPressed: () => startLesson(context, l), child: const Text('Çöz'))
                else
                  OutlinedButton(style: style, onPressed: () => startLesson(context, l), child: const Text('Çöz')),
              ]),
              if (!last) ...[const SizedBox(height: 14), const Divider()],
            ]),
          ),
        ),
      ]),
    );
  }
}

/// Konu listesinin solundan geçen yol. Tamamlanan konunun orta çizgisi sarıdır.
class _RoadStrip extends CustomPainter {
  const _RoadStrip(this.done);
  final bool done;

  @override
  void paint(Canvas c, Size s) {
    final x = s.width / 2;
    c.drawRect(Rect.fromLTWH(x - 11, 0, 22, s.height), Paint()..color = const Color(0xFF39424F));
    final p = Paint()
      ..strokeWidth = 3
      ..color = done ? Yol.sari : const Color(0x80FFFFFF);
    for (var y = 6.0; y < s.height; y += 24) {
      c.drawLine(Offset(x, y), Offset(x, min(y + 13, s.height)), p);
    }
  }

  @override
  bool shouldRepaint(_RoadStrip o) => o.done != done;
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
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                TopicGlyph(l.topic),
                const SizedBox(width: 14),
                Expanded(child: Text(l.title, style: context.t.headlineMedium)),
              ]),
              Align(
                alignment: Alignment.centerLeft,
                child: SpeakButton(text: [l.title, for (final (_, text) in l.blocks) text].join('\n')),
              ),
              LessonBody(blocks: l.blocks, visuals: l.visuals),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: () {
                  AppStore.I.markLessonRead(l.id);
                  final nav = Navigator.of(context);
                  final s = AppStore.I;
                  nav.pushReplacement(MaterialPageRoute<void>(
                      builder: (_) => PracticeScreen(
                          title: l.title,
                          questions:
                              QuestionBank.pick(lessonQuestions(s.bank, l), 15, Random(), s.seenCount))));
                },
                child: const Text('Okudum, soruları çöz', textAlign: TextAlign.center),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () {
                  AppStore.I.markLessonRead(l.id);
                  Navigator.of(context).pop();
                },
                child: const Text('Okundu olarak işaretle', textAlign: TextAlign.center),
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
