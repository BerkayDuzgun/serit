import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/store.dart';
import '../data/bank.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'exam.dart';
import 'onboarding.dart';
import 'practice.dart';
import 'settings.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final fresh = s.totalSeen == 0 && s.exams.isEmpty && s.activeExam == null;
        return PageWidth(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
            Row(children: [
              Text('Şerit', style: context.t.headlineMedium),
              const SizedBox(width: 8),
              Expanded(child: Align(alignment: Alignment.centerRight, child: _ExamChip(s))),
              IconButton(
                  tooltip: 'Ayarlar',
                  onPressed: () => push(context, const SettingsScreen()),
                  icon: const Icon(Icons.settings_outlined)),
            ]),
            const SizedBox(height: 12),
            if (fresh) ..._firstRun(context, s) else ..._regular(context, s),
          ]),
        );
      },
    );
  }

  /// Hiç soru çözmemiş kullanıcı: tek belirgin adım, altında sınavın kısa tanımı.
  List<Widget> _firstRun(BuildContext context, AppStore s) => [
        _StartCard(s),
        const SizedBox(height: 12),
        const _ExamFacts(),
      ];

  List<Widget> _regular(BuildContext context, AppStore s) {
    final due = s.dueMistakes;
    final weak = s.weakestTopic;
    return [
      _ReadinessCard(s),
      const SizedBox(height: 12),
      _GoalCard(s),
      if (s.passChance == null && s.activeExam == null) ...[
        const SizedBox(height: 12),
        _ActionRow(
          icon: Icons.timer_outlined,
          title: 'Deneme sınavına gir',
          subtitle: '$examQuestionCount soru, ${examDuration.inMinutes} dakika',
          onTap: () => push(context, const ExamIntro()),
        ),
      ],
      if (due.isNotEmpty) ...[
        const SizedBox(height: 12),
        _ActionRow(
          icon: Icons.replay,
          title: 'Yanlışlarını tekrar et',
          subtitle: '${due.length} sorunun tekrar zamanı geldi',
          onTap: () => push(context,
              PracticeScreen(title: 'Yanlışlarım', questions: due.take(25).toList())),
        ),
      ],
      if (weak != null) ...[
        const SizedBox(height: 12),
        _ActionRow(
          icon: topicIcon(weak),
          title: '${weak.title} dersine ağırlık ver',
          subtitle: 'Şu an en düşük başarın bu derste: %${(s.progress(weak).accuracy * 100).round()}',
          onTap: () => startTopic(context, weak),
        ),
      ],
      const SizedBox(height: 24),
      Text('Dersler', style: context.t.titleLarge),
      const SizedBox(height: 10),
      Panel(
        padding: EdgeInsets.zero,
        child: Column(children: [
          for (final t in Topic.values) ...[
            if (t.index > 0) const Divider(indent: 60),
            _TopicRow(t, s),
          ],
        ]),
      ),
    ];
  }
}

/// Dört dersten sınav dağılımına yakın karışık test; az görülen sorular önce gelir.
void _startMixed(BuildContext context, AppStore s, int n, {bool sceneFirst = false}) {
  final r = Random();
  final qs = s.bank.buildExam(r, seenCount: s.seenCount)..shuffle(r);
  if (sceneFirst) {
    // İlk soru, tanıtımda görülen kavşaklardan biri olsun.
    final i = qs.indexWhere((q) => q.scene != null);
    if (i > 0) qs.insert(0, qs.removeAt(i));
  }
  push(context, PracticeScreen(title: 'Karışık alıştırma', questions: qs.take(n).toList()));
}

/// Dersten 20 soruluk alıştırma; az görülen sorular önce gelir.
void startTopic(BuildContext context, Topic t) {
  final s = AppStore.I;
  push(
      context,
      PracticeScreen(
          title: t.title, questions: QuestionBank.pick(s.bank.of(t), 20, Random(), s.seenCount)));
}

class _ExamChip extends StatelessWidget {
  const _ExamChip(this.s);
  final AppStore s;

  @override
  Widget build(BuildContext context) {
    final d = s.daysToExam;
    final label = switch (d) {
      null => 'Sınav tarihi',
      < 0 => 'Yeni tarih seç',
      0 => 'Sınav bugün',
      1 => 'Sınav yarın',
      _ => 'Sınava $d gün',
    };
    return TextButton.icon(
      onPressed: () async {
        final p = await pickExamDate(context, s.examDate);
        if (p != null) s.update(() => s.examDate = p);
      },
      icon: const Icon(Icons.event_outlined, size: 19),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

/// Koyu asfalt kart; ana sayfanın tek birincil adımını taşır.
class _RoadCard extends StatelessWidget {
  const _RoadCard({required this.children, required this.action, required this.onAction});
  static const fg = Color(0xFFF2F5F8);
  static const soft = Color(0xFFB7C1CE);
  final List<Widget> children;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Yol.asfalt, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ...children,
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Yol.sari, foregroundColor: Yol.asfalt),
              onPressed: onAction,
              child: Text(action, textAlign: TextAlign.center),
            ),
          ),
        ]),
      );
}

class _StartCard extends StatelessWidget {
  const _StartCard(this.s);
  static const count = 10;
  final AppStore s;

  @override
  Widget build(BuildContext context) => _RoadCard(
        action: 'İlk $count soruyu çöz',
        onAction: () => _startMixed(context, s, count, sceneFirst: true),
        children: [
          Text('$count soruyla başla', style: context.t.headlineMedium!.copyWith(color: _RoadCard.fg)),
          const SizedBox(height: 6),
          Text('Dört dersten karışık sorular. Her cevaptan sonra doğrusunu ve nedenini görürsün, süre yok.',
              style: context.t.bodyLarge!.copyWith(color: _RoadCard.soft)),
          const SizedBox(height: 16),
          const RoadProgress(0),
        ],
      );
}

class _ExamFacts extends StatelessWidget {
  const _ExamFacts();

  @override
  Widget build(BuildContext context) {
    final soft = context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant);
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Sınavda seni ne bekliyor?', style: context.t.titleMedium),
        const SizedBox(height: 4),
        Text(
            '$examQuestionCount soru, ${examDuration.inMinutes} dakika. Geçmek için $examPassCorrect doğru gerekir.',
            style: soft),
        const SizedBox(height: 10),
        for (final t in Topic.values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(children: [
              Icon(topicIcon(t), color: context.c.primary, size: 22),
              const SizedBox(width: 12),
              Expanded(child: Text(t.title, style: context.t.bodyLarge)),
              Text('${t.examCount} soru', style: soft),
            ]),
          ),
        const SizedBox(height: 4),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(64, 48), padding: EdgeInsets.zero),
          onPressed: () => push(context, const ExamIntro()),
          child: const Text('Önce deneme sınavını gör'),
        ),
      ]),
    );
  }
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
    return _RoadCard(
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
        if (p == null) ...[
          Text('Geçme tahminin', style: context.t.titleMedium!.copyWith(color: _RoadCard.fg)),
          const SizedBox(height: 4),
          Text('Tahmin için $left farklı soru daha çöz.',
              style: context.t.bodyMedium!.copyWith(color: _RoadCard.soft)),
        ] else
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('%${min(99, (p * 100).round())}',
                style: context.t.displaySmall!.copyWith(color: Yol.sari, fontSize: 46, height: 1)),
            const SizedBox(width: 12),
            Expanded(
                child: Text('Bugün sınava girsen geçme tahminin',
                    style: context.t.bodyMedium!.copyWith(color: _RoadCard.fg, height: 1.25))),
          ]),
        const SizedBox(height: 14),
        RoadProgress(p ?? s.totalSeen / 30),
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
            Icon(Icons.local_fire_department, size: 20, color: context.dark ? Yol.sari : const Color(0xFFC46A00)),
            const SizedBox(width: 4),
            Text('$streak gün', style: context.t.labelLarge),
          ],
        ]),
        const SizedBox(height: 10),
        Bar(done / goal, color: done >= goal ? context.good : null),
        // Tahmin henüz yokken üstteki kart zaten soru çözmeye götürür.
        if (s.passChance != null || s.activeExam != null) ...[
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _startMixed(context, s, 15),
              child: const Text('15 karışık soru çöz'),
            ),
          ),
        ],
      ]),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Panel(
        onTap: onTap,
        child: Row(children: [
          Icon(icon, color: context.c.primary),
          const SizedBox(width: 14),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: context.t.titleMedium),
            Text(subtitle, style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
          ])),
          const Icon(Icons.chevron_right),
        ]),
      );
}

class _TopicRow extends StatelessWidget {
  const _TopicRow(this.t, this.s);
  final Topic t;
  final AppStore s;

  @override
  Widget build(BuildContext context) {
    final p = s.progress(t);
    return InkWell(
      onTap: () => startTopic(context, t),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Icon(topicIcon(t), color: context.c.primary, size: 28),
          const SizedBox(width: 16),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(t.title, style: context.t.titleMedium)),
              Text('${p.known} / ${p.total}',
                  style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
            ]),
            const SizedBox(height: 8),
            Bar(p.total == 0 ? 0 : p.known / p.total, height: 6),
            const SizedBox(height: 6),
            Text('Sınavda ${t.examCount} soru',
                style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant, fontSize: 14)),
          ])),
        ]),
      ),
    );
  }
}
