import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/ads.dart';
import '../core/readiness.dart';
import '../core/store.dart';
import '../data/achievements.dart';
import '../data/bank.dart';
import '../data/models.dart';
import '../data/topic_tests.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'achievements.dart';
import 'practice.dart';

class ProgressTab extends StatelessWidget {
  const ProgressTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final answered = s.stats.values.fold(0, (a, b) => a + b.seen);
        final exams = s.exams.reversed.toList();
        final full = s.exams.where((e) => e.total == examQuestionCount).toList();
        final groups = [for (final t in Topic.values) ..._groupStats(s, t)];
        final hard = groups.where((g) => g.seen >= 5 && g.accuracy < .7).toList()
          ..sort((a, b) => a.accuracy.compareTo(b.accuracy));
        return PageWidth(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
            Text('İlerleme', style: context.t.headlineMedium),
            const SizedBox(height: 14),
            _Totals(s, answered),
            const SizedBox(height: 12),
            Panel(padding: EdgeInsets.zero, child: _AchievementsRow(s)),
            if (answered == 0) ...[
              const SizedBox(height: 12),
              Panel(
                  child: Text(
                      'Soru çözdükçe haftalık grafiğin, ders başarın ve sınav puanların burada görünür.',
                      style: context.t.bodyLarge)),
            ] else ...[
              const SectionTitle('Son yedi gün'),
              Panel(child: _Week(s)),
              if (hard.isNotEmpty) ...[
                const SectionTitle('En çok zorlandığın konular', note: 'Dokun, o konudan 15 soru çöz.'),
                Panel(
                  padding: EdgeInsets.zero,
                  child: Column(children: [
                    for (final (i, g) in hard.take(3).indexed) ...[
                      if (i > 0) const Divider(),
                      _GroupRow(g),
                    ],
                  ]),
                ),
              ],
              const SectionTitle('Ders başarısı', note: 'Konularını görmek için derse dokun.'),
              Panel(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  for (final t in Topic.values) ...[
                    if (t.index > 0) const Divider(),
                    _TopicTile(t, s.progress(t), [for (final g in groups) if (g.group.topic == t) g]),
                  ],
                ]),
              ),
            ],
            const SectionTitle('Sınavlar'),
            if (exams.isEmpty)
              Panel(child: Text('Henüz sınav çözmedin.', style: context.t.bodyLarge))
            else ...[
              if (full.length > 1) ...[
                Panel(child: _Trend(full.length > 12 ? full.sublist(full.length - 12) : full)),
                const SizedBox(height: 12),
              ],
              if (full.isNotEmpty) ...[
                Text(
                    full.length == 1
                        ? '50 soruluk bir deneme çözdün, puanın ${full.first.score}.'
                        : '${full.length} denemenin ${full.where((e) => e.passed).length} tanesinde geçtin. En iyi puanın ${full.map((e) => e.score).reduce(max)}.',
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
            const SizedBox(height: 16),
            const InlineAd(),
          ]),
        );
      },
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals(this.s, this.answered);
  final AppStore s;
  final int answered;

  @override
  Widget build(BuildContext context) {
    final correct = s.stats.values.fold(0, (a, b) => a + b.correct);
    final cells = [
      (answered == 0 ? '-' : '%${(correct / answered * 100).round()}', 'doğru cevap oranı'),
      ('${s.totalSeen}', 'farklı soru gördün'),
      ('${longestStreak(s.days)}', 'gün, en uzun serin'),
      ('${s.exams.length}', 'sınav bitirdin'),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      RoadCard(children: [
        Text('Toplam cevap', style: context.t.titleMedium!.copyWith(color: Yol.cizgi)),
        const SizedBox(height: 10),
        Odometer(answered, label: '$answered cevap'),
      ]),
      const SizedBox(height: 10),
      EqualGrid(
        count: cells.length,
        itemBuilder: (context, i, _) => Panel(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(cells[i].$1, style: context.t.headlineMedium),
            Text(cells[i].$2, style: context.soft.copyWith(fontSize: 14)),
          ]),
        ),
      ),
    ]);
  }
}

class _AchievementsRow extends StatelessWidget {
  const _AchievementsRow(this.s);
  final AppStore s;

  @override
  Widget build(BuildContext context) {
    final all = achievementStates(s);
    final earned = all.where((a) => a.earned).length;
    final next = (all.where((a) => !a.earned).toList()..sort((a, b) => b.ratio.compareTo(a.ratio))).firstOrNull;
    return LinkRow(
      glyph: const SignGlyph(Icons.emoji_events_outlined, shape: GlyphShape.baklava, color: Yol.sari),
      title: 'Başarılar, $earned / ${all.length}',
      subtitle: next == null
          ? 'Bütün rozetleri kazandın'
          : 'Sıradaki: ${next.badge.title}, ${next.current} / ${next.badge.target}',
      onTap: () => push(context, const AchievementsScreen()),
    );
  }
}

/// Bir konudaki durum; konular konu testlerindekiyle aynıdır.
class _GroupStat {
  const _GroupStat(this.group, this.questions, this.seen, this.known);
  final TestGroup group;
  final List<Question> questions;
  final int seen, known;
  double get accuracy => seen == 0 ? 0 : known / seen;
}

List<_GroupStat> _groupStats(AppStore s, Topic t) {
  final out = <_GroupStat>[];
  for (final g in topicTests(s.bank)[t] ?? const <TestGroup>[]) {
    // Son test önceki sorularla tamamlandığı için aynı soru iki kez sayılmasın.
    final qs = {for (final test in g.tests) for (final q in test.questions) q.id: q};
    var seen = 0, known = 0;
    for (final id in qs.keys) {
      final st = s.stats[id];
      if (st == null || st.seen == 0) continue;
      seen++;
      if (st.last) known++;
    }
    out.add(_GroupStat(g, qs.values.toList(), seen, known));
  }
  return out;
}

class _GroupRow extends StatelessWidget {
  const _GroupRow(this.g);
  final _GroupStat g;

  @override
  Widget build(BuildContext context) {
    final t = g.group.topic;
    return InkWell(
      onTap: () => push(
          context,
          PracticeScreen(
              title: g.group.title,
              questions: QuestionBank.pick(g.questions, 15, Random(), AppStore.I.seenCount))),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(g.group.title, style: context.t.bodyLarge!.copyWith(height: 1.3))),
            const SizedBox(width: 10),
            Text(g.seen == 0 ? 'Yok' : '%${(g.accuracy * 100).round()}',
                semanticsLabel: g.seen == 0 ? 'Henüz soru görmedin' : null, style: context.t.titleMedium),
          ]),
          const SizedBox(height: 6),
          Bar(g.accuracy, color: context.ders(t), height: 6),
          const SizedBox(height: 4),
          Text('${g.questions.length} sorudan ${g.seen} tanesini gördün',
              style: context.soft.copyWith(fontSize: 14)),
        ]),
      ),
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile(this.t, this.p, this.groups);
  final Topic t;
  final TopicProgress p;
  final List<_GroupStat> groups;

  @override
  Widget build(BuildContext context) => ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        iconColor: context.c.onSurfaceVariant,
        collapsedIconColor: context.c.onSurfaceVariant,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(topicIcon(t), color: context.ders(t), size: 24),
            const SizedBox(width: 10),
            Expanded(child: Text(t.title, style: context.t.titleMedium)),
            const SizedBox(width: 8),
            Text(p.seen == 0 ? 'Yok' : '%${(p.accuracy * 100).round()}',
                semanticsLabel: p.seen == 0 ? 'Henüz soru görmedin' : null, style: context.t.titleMedium),
          ]),
          const SizedBox(height: 8),
          Bar(p.accuracy, color: context.ders(t), height: 8),
        ]),
        children: [
          for (final g in groups) ...[const Divider(), _GroupRow(g)],
        ],
      );
}

class _Week extends StatelessWidget {
  const _Week(this.s);
  final AppStore s;
  static const plot = 100.0;

  @override
  Widget build(BuildContext context) {
    const names = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    final t = s.now();
    int solved(int ago) => s.days[dayKey(DateTime(t.year, t.month, t.day - ago))] ?? 0;
    final vals = [for (var i = 6; i >= 0; i--) solved(i)];
    final total = vals.fold(0, (a, b) => a + b);
    final before = [for (var i = 7; i < 14; i++) solved(i)].fold(0, (a, b) => a + b);
    final top = max(s.dailyGoal, vals.reduce(max));
    String day(int i) => names[DateTime(t.year, t.month, t.day - 6 + i).weekday - 1];
    final small = context.soft.copyWith(fontSize: 13);
    Widget fit(Text text) => FittedBox(fit: BoxFit.scaleDown, child: text);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('$total soru', style: context.t.titleLarge),
      Text(before == 0 ? 'Günde ortalama ${(total / 7).round()} soru.' : 'Önceki yedi günde $before soru çözmüştün.',
          style: context.soft),
      const SizedBox(height: 14),
      Stack(alignment: Alignment.bottomCenter, children: [
        const SizedBox(height: plot + 2, width: double.infinity),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Semantics(
                label: '${day(i)}, ${vals[i]} soru',
                excludeSemantics: true,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  if (vals[i] > 0) fit(Text('${vals[i]}', style: small.copyWith(color: context.c.onSurface))),
                  const SizedBox(height: 3),
                  Container(
                    width: 22,
                    height: vals[i] == 0 ? 3 : max(6, plot * vals[i] / top),
                    decoration: BoxDecoration(
                        color: vals[i] == 0
                            ? context.c.surfaceContainerHighest
                            : vals[i] >= s.dailyGoal
                                ? context.good
                                : context.c.primary,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
                  ),
                ]),
              ),
            ),
        ]),
        Positioned(
          left: 0,
          right: 0,
          bottom: plot * s.dailyGoal / top,
          child: CustomPaint(size: const Size(double.infinity, 1.5), painter: _Dashes(context.c.onSurfaceVariant)),
        ),
      ]),
      const SizedBox(height: 6),
      Row(children: [
        for (var i = 0; i < 7; i++) Expanded(child: ExcludeSemantics(child: fit(Text(day(i), style: small)))),
      ]),
      const SizedBox(height: 10),
      Text('Kesikli çizgi: günlük ${s.dailyGoal} soru hedefi. Yeşil sütun: hedef tamam.', style: small),
    ]);
  }
}

class _Dashes extends CustomPainter {
  const _Dashes(this.color);
  final Color color;

  @override
  void paint(Canvas c, Size s) => _dashed(c, 0, s.width, s.height / 2, color);

  @override
  bool shouldRepaint(_Dashes o) => o.color != color;
}

void _dashed(Canvas c, double from, double to, double y, Color color) {
  final p = Paint()
    ..strokeWidth = 1.5
    ..color = color;
  for (var x = from; x < to; x += 10) {
    c.drawLine(Offset(x, y), Offset(min(x + 6, to), y), p);
  }
}

/// Son denemelerin puan çizgisi. Dokunulan noktanın sınavı üstte yazar; başta en son sınav seçilidir.
class _Trend extends StatefulWidget {
  const _Trend(this.exams);

  /// Eskiden yeniye, en az iki sınav.
  final List<ExamRecord> exams;

  @override
  State<_Trend> createState() => _TrendState();
}

class _TrendState extends State<_Trend> {
  ExamRecord? picked;

  @override
  Widget build(BuildContext context) {
    final es = widget.exams;
    final at = picked == null ? -1 : es.indexOf(picked!);
    final i = at < 0 ? es.length - 1 : at;
    final e = es[i];
    final label = TextPainter(
      text: TextSpan(text: '100', style: context.soft.copyWith(fontSize: 13)),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final gutter = label.width + 10, half = label.height / 2;
    label.dispose();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('${e.score} puan', style: context.t.titleLarge),
      Text('${e.title}, ${trDate(e.time)}', style: context.soft),
      const SizedBox(height: 12),
      LayoutBuilder(builder: (context, box) {
        void pick(Offset p) {
          final x = _TrendPainter.pad + gutter;
          final w = box.maxWidth - x - _TrendPainter.pad;
          final k = ((p.dx - x) / w * (es.length - 1)).round().clamp(0, es.length - 1);
          if (es[k] != picked) setState(() => picked = es[k]);
        }

        return Semantics(
          label: 'Son ${es.length} denemenin puanları, eskiden yeniye: ${es.map((e) => e.score).join(', ')}',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => pick(d.localPosition),
            onHorizontalDragUpdate: (d) => pick(d.localPosition),
            child: CustomPaint(
              size: Size(box.maxWidth, 150 + 2 * half),
              painter: _TrendPainter(
                scores: [for (final e in es) e.score],
                selected: i,
                gutter: gutter,
                half: half,
                line: context.c.primary,
                ink: context.c.onSurfaceVariant,
                grid: context.c.outlineVariant,
                surface: context.c.surfaceContainerLowest,
                label: context.soft.copyWith(fontSize: 13),
                scaler: MediaQuery.textScalerOf(context),
              ),
            ),
          ),
        );
      }),
      const SizedBox(height: 8),
      Text('Kesikli çizgi: geçme puanı 70. Sınavı görmek için noktaya dokun.',
          style: context.soft.copyWith(fontSize: 13)),
    ]);
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({
    required this.scores,
    required this.selected,
    required this.gutter,
    required this.half,
    required this.line,
    required this.ink,
    required this.grid,
    required this.surface,
    required this.label,
    required this.scaler,
  });
  static const pad = 6.0;
  final List<int> scores;
  final int selected;
  final double gutter, half;
  final Color line, ink, grid, surface;
  final TextStyle label;
  final TextScaler scaler;

  @override
  void paint(Canvas c, Size s) {
    final h = s.height - 2 * half;
    final left = pad + gutter, w = s.width - left - pad;
    double y(num v) => half + h * (1 - v / 100);
    for (final v in const [0, 70, 100]) {
      final tp = TextPainter(
          text: TextSpan(text: '$v', style: label), textDirection: TextDirection.ltr, textScaler: scaler)
        ..layout();
      tp.paint(c, Offset(gutter - 10 - tp.width, y(v) - tp.height / 2));
      tp.dispose();
      if (v == 70) {
        _dashed(c, gutter, s.width, y(v), ink);
      } else {
        c.drawLine(Offset(gutter, y(v)), Offset(s.width, y(v)), Paint()..color = grid);
      }
    }
    final pts = [
      for (var i = 0; i < scores.length; i++) Offset(left + w * i / max(1, scores.length - 1), y(scores[i])),
    ];
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    c.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = line);
    for (final (i, p) in pts.indexed) {
      final r = i == selected ? 7.0 : 4.0;
      c.drawCircle(p, r + 2, Paint()..color = surface);
      c.drawCircle(p, r, Paint()..color = line);
    }
  }

  @override
  bool shouldRepaint(_TrendPainter o) => true;
}
