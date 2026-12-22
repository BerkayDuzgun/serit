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

/// Anında geri bildirimli alıştırma. Bu ekranda reklam gösterilmez.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.title, required this.questions});
  final String title;
  final List<Question> questions;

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
      if (scroll.hasClients) {
        scroll.animateTo(
          scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _next() {
    if (selected == null) return;
    if (i + 1 >= widget.questions.length) {
      AppStore.I.sessionFinished();
      setState(() => done = true);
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
        body: const Center(child: Text('Burada henüz soru yok.')),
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
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), automaticallyImplyLeading: false),
      body: SafeArea(
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('$n soruda $correct doğru', style: context.t.displaySmall),
              const SizedBox(height: 14),
              RoadProgress(correct / n),
              const SizedBox(height: 14),
              Text(
                wrong.isEmpty
                    ? 'Hepsi doğru.'
                    : '${wrong.length} yanlışın tekrar listene eklendi. Farklı günlerde iki kez doğru yapınca listeden çıkar.',
                style: context.t.bodyLarge,
              ),
              const SizedBox(height: 24),
              if (wrong.isNotEmpty) ...[
                FilledButton(
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => PracticeScreen(title: 'Yanlışları tekrar', questions: List.of(wrong)),
                    ),
                  ),
                  child: const Text('Yanlışları şimdi tekrar çöz'),
                ),
                const SizedBox(height: 10),
              ],
              OutlinedButton(
                onPressed: () async {
                  if (leaving) return;
                  leaving = true;
                  await Ads.afterSession(n);
                  if (context.mounted) Navigator.of(context).pop();
                },
                child: const Text('Bitir'),
              ),
            ],
          ),
        ),
      ),
    );
  }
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
