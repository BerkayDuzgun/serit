import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/ads.dart';
import '../core/store.dart';
import '../data/bank.dart';
import '../data/daily.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'exam_list.dart';

/// Yarım kalan sınav [day] gününün sınavıysa onu döndürür.
ActiveExam? _unfinished(AppStore s, int day) {
  final a = s.activeExam;
  return a != null && a.kind == ExamKind.gunun && a.no == day ? a : null;
}

/// Ana sayfadaki günün sınavı kartı: bugün çözüldü mü, puan kaç.
class DailyCard extends StatelessWidget {
  const DailyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final today = s.now();
        final best = s.bestByNo(ExamKind.gunun)[dayCode(today)];
        final active = _unfinished(s, dayCode(today));
        return Panel(
          onTap: () => push(context, const DailyScreen()),
          child: Row(children: [
            Icon(best == null ? Icons.today_outlined : Icons.event_available, color: context.c.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Günün sınavı', style: context.t.titleMedium),
                Text(
                  active != null
                      ? 'Yarım kaldı, ${active.answers.length} / ${active.total} cevaplı'
                      : best != null
                          ? 'Bugün çözdün, ${best.passed ? 'geçtin' : 'kaldın'}'
                          : '${dayName(today)}, $examQuestionCount soru, ${examDuration.inMinutes} dakika',
                  style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant),
                ),
              ]),
            ),
            const SizedBox(width: 8),
            if (best != null)
              Text('${best.score}',
                  semanticsLabel: '${best.score} puan',
                  style: context.t.titleLarge!.copyWith(color: best.passed ? context.good : context.bad))
            else
              const Icon(Icons.chevron_right),
          ]),
        );
      },
    );
  }

}

/// Günün sınavı ve çözülen günlerin takvimi.
class DailyScreen extends StatelessWidget {
  const DailyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    return Scaffold(
      appBar: AppBar(title: const Text('Günün sınavı')),
      body: SafeArea(
        child: PageWidth(
          child: ListenableBuilder(
            listenable: s,
            builder: (context, _) {
              final now = s.now();
              final today = DateTime(now.year, now.month, now.day);
              final best = s.bestByNo(ExamKind.gunun);
              Widget side(Widget child) =>
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: child);
              // Takvim, yedi sütun 48 pikselden dar kalmasın diye kenarlara daha yakındır.
              return ListView(padding: const EdgeInsets.symmetric(vertical: 16), children: [
                side(_Today(today, best[dayCode(today)], _unfinished(s, dayCode(today)))),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: _Calendar(today: today, best: best),
                ),
                const SizedBox(height: 14),
                side(Text(
                  '${best.isEmpty ? '' : 'Şimdiye kadar ${best.length} günün sınavını çözdün. '}'
                  'Kaçırdığın günlere dokunup son $dailyWindow günün sınavlarını çözebilirsin.',
                  style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant),
                )),
                const SizedBox(height: 24),
                side(const InlineAd()),
              ]);
            },
          ),
        ),
      ),
    );
  }
}

class _Today extends StatelessWidget {
  const _Today(this.today, this.best, this.active);
  final DateTime today;
  final ExamRecord? best;
  final ActiveExam? active;

  @override
  Widget build(BuildContext context) {
    final b = best, a = active;
    // Ekran açıkken gece yarısı geçtiyse yeni günün sınavı başlar; yarım kalan kendi gününde sürer.
    void start() => startExam(context, ExamKind.gunun, dayCode(a != null ? today : AppStore.I.now()));
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(trDate(today), style: context.t.titleLarge),
        const SizedBox(height: 4),
        Text(
          a != null
              ? 'Yarım kaldı: ${a.answers.length} / ${a.total} cevaplı, ${mmss(a.remaining)} kaldı.'
              : b != null
                  ? 'Bugünün sınavını çözdün. En iyi puanın ${b.score}, ${b.passed ? 'geçtin' : 'geçme sınırı 70'}.'
                  : '$examQuestionCount soru, ${examDuration.inMinutes} dakika. Her gün yeni bir sınav gelir; kaçırdığın son 30 günü de çözebilirsin.',
          style: context.t.bodyMedium,
        ),
        const SizedBox(height: 14),
        if (a == null && b != null)
          OutlinedButton(onPressed: start, child: const Text('Yeniden çöz'))
        else
          FilledButton(
              onPressed: start,
              child: Text(a != null ? 'Devam et' : 'Bugünün sınavını çöz', textAlign: TextAlign.center)),
      ]),
    );
  }
}

class _Calendar extends StatefulWidget {
  const _Calendar({required this.today, required this.best});
  final DateTime today;

  /// Gün kodu -> o günün en iyi sonucu.
  final Map<int, ExamRecord> best;

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  /// Kaç ay geriye bakılıyor.
  int back = 0;

  static int _month(DateTime d) => d.year * 12 + d.month;

  @override
  Widget build(BuildContext context) {
    final today = widget.today;
    // Takvim, çözülebilen ya da çözülmüş en eski günün ayına kadar geri gider.
    var first = DateTime(today.year, today.month, today.day - dailyWindow);
    for (final code in widget.best.keys) {
      final d = dayOfCode(code);
      if (d.isBefore(first)) first = d;
    }
    final maxBack = max(0, _month(today) - _month(first));
    final shown = min(back, maxBack);
    final month = DateTime(today.year, today.month - shown);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final lead = month.weekday - 1;
    final weeks = ((lead + days) / 7).ceil();
    return Column(children: [
      Row(children: [
        IconButton(
          tooltip: 'Önceki ay',
          onPressed: shown < maxBack ? () => setState(() => back = shown + 1) : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text('${trMonths[month.month - 1]} ${month.year}',
              textAlign: TextAlign.center, style: context.t.titleLarge),
        ),
        IconButton(
          tooltip: 'Sonraki ay',
          onPressed: shown > 0 ? () => setState(() => back = shown - 1) : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ]),
      ExcludeSemantics(
        child: Row(children: [
          for (final d in const ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(d, style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
                ),
              ),
            ),
        ]),
      ),
      for (var w = 0; w < weeks; w++)
        Row(children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: switch (w * 7 + i - lead + 1) {
                final d when d >= 1 && d <= days => _Day(
                    day: DateTime(month.year, month.month, d),
                    today: today,
                    best: widget.best[dayCode(DateTime(month.year, month.month, d))],
                  ),
                _ => const SizedBox.shrink(),
              },
            ),
        ]),
    ]);
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.today, required this.best});
  final DateTime day, today;
  final ExamRecord? best;

  @override
  Widget build(BuildContext context) {
    final b = best;
    final open = dailyOpen(day, today);
    final isToday = dayIndex(day) == dayIndex(today);
    final scale = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 1.4);
    final onTap = open ? () => startExam(context, ExamKind.gunun, dayCode(day)) : null;
    final status = b != null
        ? 'puanın ${b.score}, ${b.passed ? 'geçtin' : 'kaldın'}'
        : open
            ? 'henüz çözmedin'
            : dayIndex(day) > dayIndex(today)
                ? 'henüz açılmadı'
                : 'süresi geçti';
    final muted = b == null && !open;
    return Semantics(
      button: open,
      enabled: open,
      label: '${isToday ? 'Bugün, ' : ''}${dayName(day)}, $status',
      onTap: onTap,
      excludeSemantics: true,
      // Kareler arasındaki boşluk da dokunma alanına girer.
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Ink(
            height: 52 * scale,
            decoration: BoxDecoration(
              color: resultTint(context, b?.passed) ?? (open ? context.c.surfaceContainerLowest : null),
              borderRadius: BorderRadius.circular(10),
              border: isToday
                  ? Border.all(color: context.c.primary, width: 2)
                  : b != null
                      ? Border.all(color: b.passed ? context.good : context.bad)
                      : null,
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('${day.day}',
                      style: b == null
                          ? context.t.bodyLarge!
                              .copyWith(height: 1.2, color: muted ? context.c.onSurfaceVariant : null)
                          : context.t.bodyMedium!.copyWith(height: 1.2)),
                  if (b != null)
                    Text('${b.score}', style: context.t.titleMedium!.copyWith(height: 1.1)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
