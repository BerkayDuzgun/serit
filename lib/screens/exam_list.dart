import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/store.dart';
import '../data/bank.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'exam.dart';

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
                _ExamCard(
                  title: 'Yeni deneme',
                  text: '50 soru, 45 dakika. Daha az gördüğün sorular önce gelir.',
                  button: 'Yeni deneme başlat',
                  primary: active == null,
                  onTap: () => _choose(context, ExamKind.yeni),
                ),
                const SizedBox(height: 12),
                _ExamCard(
                  title: 'Mini sınav',
                  text: '20 soru, 18 dakika. Ders dağılımı gerçek sınava yakındır.',
                  button: 'Mini sınav başlat',
                  onTap: () => _choose(context, ExamKind.mini),
                ),
                const SizedBox(height: 24),
                Text('Numaralı denemeler', style: context.t.titleLarge),
                const SizedBox(height: 4),
                Text('Soruları sabittir. Yeniden çözüp puanını karşılaştırabilirsin.',
                    style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
                const SizedBox(height: 10),
                Panel(
                  padding: EdgeInsets.zero,
                  child: Column(children: [
                    for (var no = 1; no <= fixedExamCount; no++) ...[
                      if (no > 1) const Divider(),
                      _FixedRow(no, s.fixedExamRecords(no), () => _choose(context, ExamKind.sabit, no)),
                    ],
                  ]),
                ),
              ]);
            },
          ),
        ),
      ),
    );
  }
}

/// Sınav bilgilerini gösterir, onaylanırsa sınavı kurup açar.
Future<void> _choose(BuildContext context, ExamKind kind, [int? no]) async {
  final s = AppStore.I;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _StartSheet(kind: kind, no: no, replaces: s.activeExam?.title),
  );
  if (ok != true || !context.mounted) return;
  final r = Random();
  final qs = switch (kind) {
    ExamKind.yeni => s.bank.buildExam(r, seenCount: s.seenCount),
    ExamKind.mini => s.bank.buildMiniExam(r, seenCount: s.seenCount),
    ExamKind.sabit => s.bank.buildFixedExam(no!),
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
  const _StartSheet({required this.kind, required this.no, required this.replaces});
  final ExamKind kind;
  final int? no;

  /// Başlatılınca silinecek yarım sınavın adı.
  final String? replaces;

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

class _FixedRow extends StatelessWidget {
  const _FixedRow(this.no, this.records, this.onTap);
  final int no;
  final List<ExamRecord> records;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final best = records.isEmpty ? null : records.reduce((a, b) => b.score > a.score ? b : a);
    return ListTile(
      onTap: onTap,
      title: Text('Deneme $no', style: context.t.titleMedium),
      subtitle: Text(best == null ? 'Henüz çözmedin' : 'En iyi puanın, ${records.length} kez çözdün'),
      trailing: best == null
          ? const Icon(Icons.chevron_right)
          : Text('${best.score}',
              semanticsLabel: '${best.score} puan, ${best.passed ? 'geçti' : 'kaldı'}',
              style: context.t.titleLarge!.copyWith(color: best.passed ? context.good : context.bad)),
    );
  }
}
