import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/ads.dart';
import '../core/store.dart';
import '../data/bank.dart';
import '../data/daily.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'daily.dart';
import 'exam.dart';
import 'practice.dart';

/// Sınav seçim ekranı.
class ExamIntro extends StatelessWidget {
  const ExamIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    return Scaffold(
      appBar: AppBar(title: const Text('Sınavlar')),
      body: SafeArea(
        child: PageWidth(
          child: ListenableBuilder(
            listenable: s,
            builder: (context, _) {
              final active = s.activeExam;
              final best = s.bestByNo(ExamKind.sabit);
              return ListView(padding: const EdgeInsets.all(16), children: [
                if (active != null) ...[
                  _ExamCard(
                    title: 'Yarım kalan sınavın',
                    text:
                        '${active.title}, ${active.answers.length} / ${active.total} cevaplı, ${mmss(active.remaining)} kaldı',
                    button: 'Devam et',
                    primary: true,
                    onTap: () => push(context, ExamScreen(active)),
                  ),
                  const SizedBox(height: 12),
                ],
                const DailyCard(),
                const SizedBox(height: 12),
                _ExamCard(
                  title: 'Yeni deneme',
                  text: '50 soru, 45 dakika. Daha az gördüğün sorular önce gelir.',
                  button: 'Yeni deneme başlat',
                  primary: active == null,
                  onTap: () => startExam(context, ExamKind.yeni),
                ),
                const SizedBox(height: 12),
                Panel(
                  padding: EdgeInsets.zero,
                  child: Column(children: [
                    _ExamRow(
                      icon: Icons.timer_outlined,
                      title: 'Mini sınav',
                      text: '${ExamKind.mini.total} soru, ${ExamKind.mini.duration.inMinutes} dakika',
                      onTap: () => startExam(context, ExamKind.mini),
                    ),
                    const Divider(indent: 56),
                    _ExamRow(
                      icon: Icons.bolt_outlined,
                      title: 'Hızlı 10 soru',
                      text: 'Süre yok, doğru cevabı hemen görürsün',
                      onTap: () => _startQuick(context),
                    ),
                  ]),
                ),
                const SizedBox(height: 24),
                Text('Numaralı denemeler', style: context.t.titleLarge),
                const SizedBox(height: 4),
                Text('Soruları sabittir. Yeniden çözüp puanını karşılaştırabilirsin.',
                    style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
                const SizedBox(height: 10),
                Panel(
                  child: TileGrid(children: [
                    for (var no = 1; no <= fixedExamCount; no++)
                      _FixedTile(no, best[no], () => startExam(context, ExamKind.sabit, no)),
                  ]),
                ),
                const SizedBox(height: 24),
                const InlineAd(),
              ]);
            },
          ),
        ),
      ),
    );
  }
}

/// Dört dersten karışık on soru; bir animasyonlu kavşak içerir, az görülenler önce gelir.
void _startQuick(BuildContext context) {
  final s = AppStore.I;
  final r = Random();
  final qs = s.bank.buildMiniExam(r, seenCount: s.seenCount)..shuffle(r);
  final scene = qs.indexWhere((q) => q.scene != null);
  if (scene >= 10) qs.insert(r.nextInt(10), qs.removeAt(scene));
  push(context, PracticeScreen(title: 'Hızlı 10 soru', questions: qs.take(10).toList()));
}

/// Sınav bilgilerini gösterir, onaylanırsa sınavı kurup açar. Aynı deneme ya da aynı günün sınavı
/// yarım kaldıysa doğrudan ona döner.
///
/// [no], sabit denemede deneme numarası, günün sınavında gün kodudur ([dayCode]).
Future<void> startExam(BuildContext context, ExamKind kind, [int? no]) async {
  final s = AppStore.I;
  final active = s.activeExam;
  if (active != null && no != null && active.kind == kind && active.no == no) {
    push(context, ExamScreen(active));
    return;
  }
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _StartSheet(
      kind: kind,
      no: no,
      replaces: active?.title,
      best: no == null ? null : s.bestByNo(kind)[no]?.score,
    ),
  );
  if (ok != true || !context.mounted) return;
  final r = Random();
  final qs = switch (kind) {
    ExamKind.yeni => s.bank.buildExam(r, seenCount: s.seenCount),
    ExamKind.mini => s.bank.buildMiniExam(r, seenCount: s.seenCount),
    ExamKind.sabit => s.bank.buildFixedExam(no!),
    ExamKind.gunun => s.bank.buildDailyExam(dayOfCode(no!)),
  };
  final e = ActiveExam(
    ids: [for (final q in qs) q.id],
    seed: r.nextInt(1 << 30),
    remaining: kind.duration.inSeconds,
    duration: kind.duration,
    kind: kind,
    no: no,
  );
  unawaited(s.saveActiveExam(e));
  push(context, ExamScreen(e));
}

class _StartSheet extends StatelessWidget {
  const _StartSheet({required this.kind, required this.no, required this.replaces, required this.best});
  final ExamKind kind;
  final int? no;

  /// Başlatılınca silinecek yarım sınavın adı.
  final String? replaces;

  /// Bu sınav daha önce çözüldüyse en iyi puan.
  final int? best;

  @override
  Widget build(BuildContext context) {
    Widget row(String a, String b) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(children: [
            Expanded(child: Text(a, style: context.t.bodyLarge)),
            const SizedBox(width: 12),
            Text(b, style: context.t.titleMedium),
          ]),
        );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(kind.label(no), style: context.t.headlineMedium),
          const SizedBox(height: 8),
          row('Süre', '${kind.duration.inMinutes} dakika'),
          const Divider(),
          row('Geçme notu', '70 (${passCorrectFor(kind.total)} doğru)'),
          if (best != null) ...[
            const Divider(),
            row('En iyi puanın', '$best'),
          ],
          for (final t in examTopicOrder) ...[
            const Divider(),
            row(t.title, '${kind.counts[t]} soru'),
          ],
          const SizedBox(height: 10),
          Text(
              'Yanlış cevaplar doğruları götürmez, bu yüzden boş bırakma. Sınavdan çıkarsan süre durur, sonra kaldığın yerden sürdürürsün.',
              style: context.t.bodyMedium),
          if (replaces != null) ...[
            const SizedBox(height: 10),
            Text('Yarım kalan sınavın ($replaces) silinecek.',
                style: context.t.bodyMedium!.copyWith(color: context.bad, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 16),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(replaces == null ? 'Sınavı başlat' : 'Yarım kalanı sil ve başlat',
                  textAlign: TextAlign.center)),
        ]),
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard(
      {required this.title, required this.text, required this.button, required this.onTap, this.primary = false});
  final String title, text, button;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title, style: context.t.titleLarge),
          const SizedBox(height: 4),
          Text(text, style: context.t.bodyMedium),
          const SizedBox(height: 14),
          primary
              ? FilledButton(onPressed: onTap, child: Text(button))
              : OutlinedButton(onPressed: onTap, child: Text(button)),
        ]),
      );
}

class _ExamRow extends StatelessWidget {
  const _ExamRow({required this.icon, required this.title, required this.text, required this.onTap});
  final IconData icon;
  final String title, text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: Icon(icon, color: context.c.primary),
        title: Text(title, style: context.t.titleMedium),
        subtitle: Text(text),
        trailing: const Icon(Icons.chevron_right),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      );
}

class _FixedTile extends StatelessWidget {
  const _FixedTile(this.no, this.best, this.onTap);
  final int no;
  final ExamRecord? best;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final b = best;
    return NumberTile(
      no: no,
      label: b == null
          ? 'Deneme $no, henüz çözmedin'
          : 'Deneme $no, en iyi puanın ${b.score}, ${b.passed ? 'geçtin' : 'kaldın'}',
      passed: b?.passed,
      onTap: onTap,
      child: b == null
          ? Text('Çöz', style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant))
          : Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(b.passed ? Icons.check : Icons.close, size: 16, color: b.passed ? context.good : context.bad),
              const SizedBox(width: 3),
              Text('${b.score}', style: context.t.bodyMedium!.copyWith(fontWeight: FontWeight.w600)),
            ]),
    );
  }
}

/// Eşit genişlikte karelerden ızgara; sütun sayısı genişliğe ve yazı ölçeğine göre değişir.
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.children});
  static const _gap = 8.0;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scale = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.0);
    return LayoutBuilder(builder: (_, box) {
      final columns = max(2, ((box.maxWidth + _gap) / (58 * scale + _gap)).floor());
      final width = ((box.maxWidth - _gap * (columns - 1)) / columns).floorToDouble();
      return Wrap(spacing: _gap, runSpacing: _gap, children: [
        for (final c in children) SizedBox(width: width, child: c),
      ]);
    });
  }
}

/// Numaralı deneme ya da konu testi karesi. [passed] boşsa henüz çözülmemiştir.
class NumberTile extends StatelessWidget {
  const NumberTile(
      {super.key, required this.no, required this.label, required this.onTap, required this.child, this.passed});
  final int no;

  /// Ekran okuyucunun okuyacağı tam açıklama.
  final String label;
  final bool? passed;
  final VoidCallback onTap;

  /// Numaranın altındaki sonuç; sığmazsa küçülür.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = switch (passed) {
      null => null,
      true => context.good,
      false => context.bad,
    };
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: resultTint(context, passed) ?? context.c.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: color == null ? BorderSide.none : BorderSide(color: color, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('$no', style: context.t.titleMedium),
                const SizedBox(height: 2),
                FittedBox(fit: BoxFit.scaleDown, child: child),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Geçti / kaldı zemin tonu; sonuç yoksa null.
Color? resultTint(BuildContext context, bool? passed) => passed == null
    ? null
    : Color.alphaBlend(
        (passed ? context.good : context.bad).withValues(alpha: .13), context.c.surfaceContainerLowest);
