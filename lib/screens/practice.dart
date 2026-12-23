import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../core/ads.dart';
import '../core/store.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/question_card.dart';

/// Anında geri bildirimli alıştırma. Soru çözülürken reklam gösterilmez; özette düğmelerin altında tek alan vardır.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.title, required this.questions, this.onFinished});
  final String title;
  final List<Question> questions;

  /// Son soru da cevaplanıp özete geçilirken bir kez çağrılır.
  final void Function(int correct, int total)? onFinished;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final int seed = Random().nextInt(1 << 30);
  final scroll = ScrollController();
  int i = 0;
  int correct = 0;
  final wrong = <Question>[];
  int? selected;
  bool done = false;
  bool leaving = false;

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void _select(int o) {
    if (selected != null) return;
    final q = widget.questions[i];
    setState(() {
      selected = o;
      o == 0 ? correct++ : wrong.add(q);
    });
    AppStore.I.answer(q.id, o == 0);
    // Sahne sorularında animasyon görünür kalsın diye kaydırılmaz.
    if (q.scene != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        scroll.jumpTo(scroll.position.maxScrollExtent);
      } else {
        scroll.animateTo(
          scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _next() {
    if (selected == null || done) return;
    if (i + 1 >= widget.questions.length) {
      setState(() => done = true);
      widget.onFinished?.call(correct, widget.questions.length);
      AppStore.I.sessionFinished(widget.questions.length);
      return;
    }
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
      i++;
      selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Burada henüz soru yok. Yanlış yaptığın ve yıldızladığın sorular kendiliğinden eklenir.',
              textAlign: TextAlign.center,
              style: context.t.bodyLarge,
            ),
          ),
        ),
      );
    }
    if (done) return _summary(context);
    final q = widget.questions[i];
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), actions: [QuestionActions(q), const SizedBox(width: 4)]),
      body: SafeArea(
        child: PageWidth(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    Expanded(child: Bar((i + (selected == null ? 0 : 1)) / widget.questions.length)),
                    const SizedBox(width: 12),
                    Text('${i + 1} / ${widget.questions.length}', style: context.t.labelLarge),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scroll,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: QuestionCard(
                    key: ValueKey(q.id),
                    q: q,
                    seed: seed,
                    selected: selected,
                    reveal: selected != null,
                    onSelect: selected == null ? _select : null,
                    instantFeedback: true,
                  ),
                ),
              ),
              // Cevaptan önce de yerini korur; çift dokunuş yeni sorunun şıkkına denk gelmez.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: selected == null ? null : _next,
                    child: Text(i + 1 >= widget.questions.length ? 'Sonucu gör' : 'Sonraki soru'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summary(BuildContext context) {
    final n = widget.questions.length;
    final s = AppStore.I;
    final topics = [
      for (final t in Topic.values)
        if (widget.questions.any((q) => q.topic == t)) t,
    ];
    final wrongIds = {for (final q in wrong) q.id};
    final goalLeft = s.dailyGoal - s.solvedToday;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), automaticallyImplyLeading: false),
      body: SafeArea(
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              RoadCard(
                children: [
                  Text('$n soruda $correct doğru',
                      style: context.t.displaySmall!.copyWith(fontSize: 34, color: Yol.cizgi)),
                  const SizedBox(height: 14),
                  RoadProgress(correct / n),
                  const SizedBox(height: 14),
                  Text(
                    goalLeft > 0
                        ? 'Bugün ${s.solvedToday} soru çözdün. Hedefine $goalLeft soru kaldı.'
                        : 'Bugün ${s.solvedToday} soru çözdün. Günlük hedefin tamam.',
                    style: context.t.bodyLarge!.copyWith(color: Yol.cizgiSoluk),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (topics.length > 1)
                      for (final t in topics) _topicLine(context, t, wrongIds),
                    Text(
                      wrong.isEmpty
                          ? 'Hepsi doğru.'
                          : '${wrong.length} yanlışın tekrar listene eklendi. Farklı günlerde iki kez doğru yapınca listeden çıkar.',
                      style: context.t.bodyLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (wrong.isNotEmpty) ...[
                FilledButton(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => PracticeScreen(title: 'Yanlışları tekrar', questions: List.of(wrong)),
                    ),
                  ),
                  child: const Text('Yanlışları şimdi tekrar çöz', textAlign: TextAlign.center),
                ),
                const SizedBox(height: 10),
                OutlinedButton(onPressed: () => _close(context), child: const Text('Bitir')),
                const SizedBox(height: 36),
                const InlineAd(),
                const SectionTitle('Yanlış yaptıkların'),
                Panel(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final (k, q) in wrong.indexed) ...[
                        if (k > 0) const Divider(),
                        _WrongRow(q),
                      ],
                    ],
                  ),
                ),
              ] else ...[
                FilledButton(onPressed: () => _close(context), child: const Text('Bitir')),
                const SizedBox(height: 36),
                const InlineAd(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _topicLine(BuildContext context, Topic t, Set<String> wrongIds) {
    final qs = widget.questions.where((q) => q.topic == t);
    final total = qs.length;
    final ok = qs.where((q) => !wrongIds.contains(q.id)).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            children: [
              Icon(topicIcon(t), color: context.ders(t), size: 22),
              const SizedBox(width: 10),
              Expanded(child: Text(t.title, style: context.t.bodyLarge)),
              const SizedBox(width: 8),
              Text('$ok / $total', style: context.t.titleMedium),
            ],
          ),
          const SizedBox(height: 6),
          Bar(ok / total, color: context.ders(t)),
        ],
      ),
    );
  }

  Future<void> _close(BuildContext context) async {
    if (leaving) return;
    leaving = true;
    await Ads.afterSession();
    if (context.mounted) Navigator.of(context).pop();
  }
}

/// Özetteki yanlış soru: metin, varsa görsel ve doğru cevap.
class _WrongRow extends StatelessWidget {
  const _WrongRow(this.q);
  final Question q;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (q.sign != null) ...[SignImage(q.sign!, size: 48), const SizedBox(width: 12)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(q.text, style: context.t.bodyMedium),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(Icons.check_circle, size: 18, color: context.good, semanticLabel: 'Doğru cevap'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(q.options[0],
                        style: context.t.bodyMedium!.copyWith(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Favori ve hata bildirme düğmeleri.
class QuestionActions extends StatelessWidget {
  const QuestionActions(this.q, {super.key});
  final Question q;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppStore.I,
    builder: (context, _) {
      final fav = AppStore.I.favorites.contains(q.id);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Bu soruda hata bildir',
            icon: const Icon(Icons.flag_outlined),
            onPressed: () async {
              final v = (await PackageInfo.fromPlatform()).version;
              final ok = await launchUrl(
                reportUrl(q.id, v),
                mode: LaunchMode.externalApplication,
              ).catchError((_) => false);
              if (!ok && context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text('Tarayıcı açılamadı. Soru kodu: ${q.id}')));
              }
            },
          ),
          IconButton(
            tooltip: fav ? 'Favorilerden çıkar' : 'Favorilere ekle',
            icon: Icon(fav ? Icons.star : Icons.star_border, color: fav ? const Color(0xFFE0A100) : null),
            onPressed: () => AppStore.I.toggleFavorite(q.id),
          ),
        ],
      );
    },
  );
}
