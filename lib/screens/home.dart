import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/store.dart';
import '../data/bank.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'daily.dart';
import 'driving.dart';
import 'exam.dart';
import 'onboarding.dart';
import 'practice.dart';
import 'search.dart';
import 'settings.dart';
import 'sign_rush.dart';
import 'tactics.dart';
import 'topic_tests.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.onOpenSigns});

  /// Levhalar kendi sekmesinde durur; kısayol o sekmeye geçer.
  final VoidCallback onOpenSigns;

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final fresh = s.totalSeen == 0 && s.exams.isEmpty && s.activeExam == null;
        final weak = s.weakestTopic;
        return PageWidth(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            Row(children: [
              Expanded(child: Text('Şerit', style: context.t.headlineMedium)),
              IconButton(
                  tooltip: 'Ayarlar',
                  onPressed: () => push(context, const SettingsScreen()),
                  icon: const Icon(Icons.settings_outlined)),
            ]),
            const SizedBox(height: 8),
            if (fresh) ...[
              _StartCard(s),
              const SizedBox(height: 12),
              const _ExamFacts(),
            ] else ...[
              _ReadinessCard(s),
              const SizedBox(height: 12),
              _GoalCard(s),
            ],
            const SizedBox(height: 12),
            const DailyCard(),
            const SectionTitle('Hızlı erişim'),
            _Shortcuts(s, onOpenSigns),
            const SectionTitle('Dersler', note: 'Derse dokun, az gördüğün 20 soru gelsin.'),
            Panel(
              padding: EdgeInsets.zero,
              child: Column(children: [
                for (final t in Topic.values) ...[
                  if (t.index > 0) const Divider(),
                  _TopicRow(t, s, weakest: t == weak),
                ],
              ]),
            ),
          ]),
        );
      },
    );
  }
}

/// Karışık test: tekrar zamanı gelen yanlışlar, zayıf ders ve az görülen sorular.
void _startMixed(BuildContext context, AppStore s, int n, {bool sceneFirst = false}) {
  final qs = s.mixedPractice(n, Random());
  if (sceneFirst) {
    // İlk soru, tanıtımda görülen kavşaklardan biri olsun.
    final i = qs.indexWhere((q) => q.scene != null);
    if (i > 0) qs.insert(0, qs.removeAt(i));
  }
  push(context, PracticeScreen(title: 'Karışık alıştırma', questions: qs));
}

/// Dersten 20 soruluk alıştırma; az görülen sorular önce gelir.
void startTopic(BuildContext context, Topic t) {
  final s = AppStore.I;
  push(
      context,
      PracticeScreen(
          title: t.title, questions: QuestionBank.pick(s.bank.of(t), 20, Random(), s.seenCount)));
}

/// Animasyonlu kavşak sorularından en az görülen 20 tanesi.
void startScenes(BuildContext context) {
  final s = AppStore.I;
  push(
      context,
      PracticeScreen(
          title: 'Animasyonlu sorular',
          questions:
              QuestionBank.pick(s.bank.all.where((q) => q.scene != null), 20, Random(), s.seenCount)));
}

/// Tekrar zamanı gelenler önde olmak üzere en çok 25 yanlış.
void startMistakes(BuildContext context) => push(
    context, PracticeScreen(title: 'Yanlışlarım', questions: AppStore.I.mistakes.take(25).toList()));

class _Shortcuts extends StatelessWidget {
  const _Shortcuts(this.s, this.onOpenSigns);
  final AppStore s;
  final VoidCallback onOpenSigns;

  @override
  Widget build(BuildContext context) {
    final mistakes = s.mistakes.length, due = s.dueMistakes.length;
    final scenes = s.bank.all.where((q) => q.scene != null).length;
    final items = <(SignGlyph, String, String, VoidCallback, String?)>[
      (
        const SignGlyph(Icons.timer_outlined),
        'Deneme sınavı',
        '$examQuestionCount soru, ${examDuration.inMinutes} dakika',
        () => push(context, const ExamIntro()),
        null
      ),
      (
        const SignGlyph(Icons.checklist, shape: GlyphShape.dikdortgen),
        'Konu testleri',
        '10 soruluk kısa testler',
        () => push(context, const TopicTestsScreen()),
        null
      ),
      (
        const SignGlyph(Icons.play_arrow, shape: GlyphShape.baklava, color: Yol.sari),
        'Animasyonlu sorular',
        '$scenes soru, izleyerek öğren',
        () => startScenes(context),
        null
      ),
      (
        const SignGlyph(Icons.priority_high, shape: GlyphShape.ucgen, color: Yol.kirmizi),
        'Levhalar',
        'Levha ve göstergeler',
        onOpenSigns,
        null
      ),
      (
        const SignGlyph(Icons.bolt, color: Yol.sari),
        'Levha turu',
        s.rushBest == 0 ? 'Bir dakikada kaç levha?' : 'Rekorun ${s.rushBest} doğru',
        () => push(context, const SignRushScreen()),
        null
      ),
      (
        const SignGlyph(Icons.replay, shape: GlyphShape.sekizgen, color: Yol.kirmizi),
        'Yanlışlarım',
        mistakes == 0 ? 'Yanlışların burada toplanır' : '$mistakes soru listede',
        () => startMistakes(context),
        due == 0 ? null : '$due hazır'
      ),
      (
        const SignGlyph(Icons.lightbulb_outline, color: Color(0xFF007F66)),
        'Taktikler',
        'Sınav öncesi ve sınav anı',
        () => push(context, const TacticsScreen()),
        null
      ),
      (
        const SignGlyph(Icons.directions_car, shape: GlyphShape.dikdortgen, color: Color(0xFFA85510)),
        'Direksiyon sınavı',
        'Uygulama sınavına hazırlık',
        () => push(context, const DrivingScreen()),
        null
      ),
      (
        const SignGlyph(Icons.search, color: Color(0xFF8A3FA6)),
        'Soru ara',
        '${s.bank.all.length} soru içinde',
        () => push(context, const SearchScreen()),
        null
      ),
    ];
    return EqualGrid(
      count: items.length,
      itemBuilder: (context, i, wide) {
        final (glyph, title, subtitle, onTap, badge) = items[i];
        return FeatureTile(
            glyph: glyph, title: title, subtitle: subtitle, onTap: onTap, badge: badge, wide: wide);
      },
    );
  }
}

/// Sınava kalan günü gösteren yön levhası; dokununca tarih seçilir.
class _ExamPlate extends StatelessWidget {
  const _ExamPlate(this.s);
  final AppStore s;

  @override
  Widget build(BuildContext context) {
    final d = s.daysToExam;
    final small = context.t.labelLarge!.copyWith(fontSize: 14, height: 1.2, color: Colors.white);
    final counting = d != null && d > 0;
    final label = d == null
        ? 'Sınav tarihini seç'
        : d < 0
            ? 'Yeni sınav tarihi seç'
            : d == 0
                ? 'Sınavın bugün'
                : 'Sınava $d gün';
    return Semantics(
      button: true,
      label: counting ? '$label. Tarihi değiştir' : label,
      excludeSemantics: true,
      onTap: () => _pick(context),
      child: LevhaPlate(
        color: Yol.mavi,
        onTap: () => _pick(context),
        child: counting
            ? Column(mainAxisSize: MainAxisSize.min, children: [
                Text('Sınava', style: small),
                Text('$d', style: context.t.headlineMedium!.copyWith(height: 1.1, color: Colors.white)),
                Text('gün', style: small),
              ])
            : Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.event_outlined, size: 20, color: Colors.white),
                const SizedBox(width: 8),
                Flexible(child: Text(label, style: small)),
              ]),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final p = await pickExamDate(context, s.examDate);
    if (p != null) s.update(() => s.examDate = p);
  }
}

class _StartCard extends StatelessWidget {
  const _StartCard(this.s);
  static const count = 10;
  final AppStore s;

  @override
  Widget build(BuildContext context) => RoadCard(
        action: 'İlk $count soruyu çöz',
        onAction: () => _startMixed(context, s, count, sceneFirst: true),
        children: [
          Text('$count soruyla başla', style: context.t.headlineMedium!.copyWith(color: Yol.cizgi)),
          const SizedBox(height: 6),
          Text('Dört dersten karışık sorular. Her cevaptan sonra doğrusunu ve nedenini görürsün, süre yok.',
              style: context.t.bodyLarge!.copyWith(color: Yol.cizgiSoluk)),
          const SizedBox(height: 14),
          _ExamPlate(s),
          const SizedBox(height: 14),
          const RoadProgress(0),
        ],
      );
}

class _ExamFacts extends StatelessWidget {
  const _ExamFacts();

  @override
  Widget build(BuildContext context) => Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Sınavda seni ne bekliyor?', style: context.t.titleMedium),
          const SizedBox(height: 4),
          Text(
              '$examQuestionCount soru, ${examDuration.inMinutes} dakika. Geçmek için $examPassCorrect doğru gerekir.',
              style: context.soft),
          const SizedBox(height: 14),
          // Derslerin sınavdaki payı, soru sayısıyla orantılı.
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Row(children: [
              for (final t in Topic.values) ...[
                if (t.index > 0) const SizedBox(width: 2),
                Expanded(flex: t.examCount, child: Container(height: 14, color: context.ders(t))),
              ],
            ]),
          ),
          const SizedBox(height: 8),
          for (final t in Topic.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Icon(topicIcon(t), color: context.ders(t), size: 22),
                const SizedBox(width: 12),
                Expanded(child: Text(t.title, style: context.t.bodyLarge)),
                const SizedBox(width: 8),
                Text('${t.examCount} soru', style: context.soft),
              ]),
            ),
        ]),
      );
}

class _ReadinessCard extends StatelessWidget {
  const _ReadinessCard(this.s);
  final AppStore s;

  @override
  Widget build(BuildContext context) {
    final p = s.passChance;
    final active = s.activeExam;
    final left = 30 - s.totalSeen;
    // Tahmin çıkana kadar öncelik soru çözmek, sonra deneme sınavıdır. Yarım sınav hep önce gelir.
    final practice = left.clamp(10, 20);
    return RoadCard(
      action: active != null
          ? 'Sınava devam et (${mmss(active.remaining)} kaldı)'
          : p == null
              ? '$practice soru çöz'
              : 'Deneme sınavına gir',
      onAction: () => active != null
          ? push(context, ExamScreen(active))
          : p == null
              ? _startMixed(context, s, practice)
              : push(context, const ExamIntro()),
      children: [
        Text(p == null ? 'Geçme tahminin yolda' : 'Bugün sınava girsen geçme tahminin',
            style: context.t.titleMedium!.copyWith(color: Yol.cizgi)),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(p == null ? '${s.totalSeen} / 30' : '%${min(99, (p * 100).round())}',
                    semanticsLabel: p == null ? '30 sorudan ${s.totalSeen} tanesi çözüldü' : null,
                    style: context.t.displaySmall!
                        .copyWith(color: Yol.sari, fontSize: p == null ? 44 : 64, height: 1)),
              ),
              _ExamPlate(s),
            ],
          ),
        ),
        const SizedBox(height: 14),
        RoadProgress(p ?? s.totalSeen / 30),
        const SizedBox(height: 10),
        Text(
            p == null
                ? 'Tahmin için $left farklı soru daha çöz.'
                : 'Çözdüğün soruların doğruluğundan hesaplanır, sonuç garantisi değildir.',
            style: context.t.bodyMedium!.copyWith(color: Yol.cizgiSoluk)),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard(this.s);
  final AppStore s;

  @override
  Widget build(BuildContext context) {
    final done = s.solvedToday, goal = s.dailyGoal;
    final streak = s.streak;
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text(done >= goal ? 'Bugünkü hedef tamam' : 'Bugün $done / $goal soru',
                  style: context.t.titleMedium)),
          if (streak > 0) ...[
            const SizedBox(width: 8),
            Icon(Icons.local_fire_department, size: 22, color: context.dark ? Yol.sari : const Color(0xFFA85A00)),
            const SizedBox(width: 4),
            Text('$streak gün', semanticsLabel: '$streak gündür çalışıyorsun', style: context.t.labelLarge),
          ],
        ]),
        const SizedBox(height: 10),
        Bar(done / goal, color: done >= goal ? context.good : null, height: 10),
        const SizedBox(height: 16),
        _WeekLane(s),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => _startMixed(context, s, 15),
            child: const Text('15 karışık soru çöz', textAlign: TextAlign.center),
          ),
        ),
        if (s.dueMistakes.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('Tekrar zamanı gelen yanlışların da araya girer.', style: context.soft),
        ],
      ]),
    );
  }
}

/// Son yedi gün, şerit çizgisi gibi: çalışılan günler dolu, hedefe ulaşılanlar yeşil.
class _WeekLane extends StatelessWidget {
  const _WeekLane(this.s);
  final AppStore s;

  @override
  Widget build(BuildContext context) {
    const names = ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'];
    final t = s.now();
    final ds = [for (var i = 6; i >= 0; i--) DateTime(t.year, t.month, t.day - i)];
    final worked = ds.where((d) => (s.days[dayKey(d)] ?? 0) > 0).length;
    return Semantics(
      label: 'Son yedi günün $worked gününde çalıştın',
      excludeSemantics: true,
      child: Row(children: [
        for (final (i, d) in ds.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Column(children: [
              Container(
                height: 7,
                decoration: BoxDecoration(
                  color: switch (s.days[dayKey(d)] ?? 0) {
                    0 => context.c.surfaceContainerHighest,
                    final n when n >= s.dailyGoal => context.good,
                    _ => context.c.primary,
                  },
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 5),
              Text(names[d.weekday - 1],
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  softWrap: false,
                  style: context.soft.copyWith(
                      fontSize: 13,
                      color: i == 6 ? context.c.onSurface : null,
                      fontWeight: i == 6 ? FontWeight.w700 : null)),
            ]),
          ),
        ],
      ]),
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow(this.t, this.s, {required this.weakest});
  final Topic t;
  final AppStore s;
  final bool weakest;

  @override
  Widget build(BuildContext context) {
    final p = s.progress(t);
    return InkWell(
      onTap: () => startTopic(context, t),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          TopicGlyph(t),
          const SizedBox(width: 14),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.title, style: context.t.titleMedium),
            const SizedBox(height: 8),
            Bar(p.total == 0 ? 0 : p.known / p.total, color: context.ders(t), height: 8),
            const SizedBox(height: 6),
            Text('${p.total} sorudan ${p.known} tanesi tamam. Sınavda ${t.examCount} soru çıkar.',
                style: context.soft.copyWith(fontSize: 14)),
            if (weakest)
              Text('En düşük başarın bu derste: %${(p.accuracy * 100).round()}',
                  style: context.t.bodyMedium!.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
          ])),
        ]),
      ),
    );
  }
}
