import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/ads.dart';
import '../core/store.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/question_card.dart';
import 'practice.dart';

class ExamIntro extends StatelessWidget {
  const ExamIntro({super.key});

  @override
  Widget build(BuildContext context) {
    Widget row(String a, String b) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(children: [
            Expanded(child: Text(a, style: context.t.bodyLarge)),
            Text(b, style: context.t.titleMedium),
          ]),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Deneme sınavı')),
      body: SafeArea(
        child: PageWidth(
          child: Column(children: [
            Expanded(
              child: ListView(padding: const EdgeInsets.all(16), children: [
                Text('Gerçek e-sınavla aynı dağılım', style: context.t.headlineMedium),
                const SizedBox(height: 12),
                Panel(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Column(children: [
                    row('Süre', '45 dakika'),
                    const Divider(),
                    row('Geçme notu', '70 (35 doğru)'),
                    const Divider(),
                    for (final t in const [Topic.ilkyardim, Topic.trafik, Topic.motor, Topic.adab]) ...[
                      row(t.title, '${t.examCount} soru'),
                      if (t != Topic.adab) const Divider(),
                    ],
                  ]),
                ),
                const SizedBox(height: 14),
                Text(
                    'Yanlış cevaplar doğruları götürmez, bu yüzden boş bırakma. Ekrandan çıkarsan süre durur, sonra kaldığın yerden sürdürürsün.',
                    style: context.t.bodyMedium),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final s = AppStore.I;
                    final r = Random();
                    final e = ActiveExam(
                      ids: [for (final q in s.bank.buildExam(r, seenCount: s.seenCount)) q.id],
                      seed: r.nextInt(1 << 30),
                      remaining: examDuration.inSeconds,
                    );
                    s.saveActiveExam(e);
                    Navigator.of(context)
                        .pushReplacement(MaterialPageRoute<void>(builder: (_) => ExamScreen(e)));
                  },
                  child: const Text('Sınavı başlat'),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class ExamScreen extends StatefulWidget {
  const ExamScreen(this.exam, {super.key});
  final ActiveExam exam;
  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> with WidgetsBindingObserver {
  late final ActiveExam e = widget.exam;
  late final List<Question> qs = AppStore.I.bank.resolve(e.ids);
  late final PageController pages = PageController(initialPage: e.index);
  late final ValueNotifier<int> remaining = ValueNotifier(e.remaining);
  Timer? timer;
  bool finished = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  void _start() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      e.remaining--;
      remaining.value = e.remaining;
      if (e.remaining % 10 == 0) AppStore.I.saveActiveExam(e);
      if (e.remaining <= 0) _finish();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (finished) return;
    if (state == AppLifecycleState.resumed) {
      _start();
    } else if (state != AppLifecycleState.inactive) {
      timer?.cancel();
      AppStore.I.saveActiveExam(e);
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    pages.dispose();
    remaining.dispose();
    super.dispose();
  }

  void _finish() {
    if (finished) return;
    finished = true;
    timer?.cancel();
    final rec = AppStore.I.finishExam(e);
    // Açık olan soru listesi ya da onay penceresi varsa onları da kapat.
    Navigator.of(context).popUntil((r) => r.isFirst);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ResultScreen(exam: e, record: rec)));
  }

  Future<void> _askFinish() async {
    final blank = qs.length - e.answers.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Sınavı bitir?'),
        content: Text(blank > 0
            ? '$blank soru boş. Yanlışlar doğruyu götürmediği için boş bırakmak kazandırmaz.'
            : 'Bütün soruları cevapladın. Bitirdikten sonra cevap değiştiremezsin.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Sınava dön')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sınavı bitir')),
        ],
      ),
    );
    if (ok == true && mounted) _finish();
  }

  void _palette() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(c).height * .7),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${e.answers.length} cevaplı, ${qs.length - e.answers.length} boş, ${e.marked.length} işaretli',
                  style: context.t.titleMedium),
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (var i = 0; i < qs.length; i++)
                  _Cell(
                    n: i + 1,
                    answered: e.answers.containsKey(qs[i].id),
                    marked: e.marked.contains(qs[i].id),
                    current: i == e.index,
                    onTap: () {
                      Navigator.pop(c);
                      pages.jumpToPage(i);
                    },
                  ),
              ]),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(c);
                      _askFinish();
                    },
                    child: const Text('Sınavı bitir')),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = qs[e.index];
    final marked = e.marked.contains(q.id);
    return PopScope(
      onPopInvokedWithResult: (did, _) {
        if (did && !finished) AppStore.I.saveActiveExam(e);
      },
      child: Scaffold(
        appBar: AppBar(
          title: ValueListenableBuilder(
            valueListenable: remaining,
            builder: (_, r, _) => Text(mmss(r),
                semanticsLabel: 'Kalan süre ${r ~/ 60} dakika',
                style: context.t.titleLarge!.copyWith(
                    color: r < 300 ? context.bad : null, fontFeatures: const [FontFeature.tabularFigures()])),
          ),
          actions: [
            IconButton(
              tooltip: marked ? 'İşareti kaldır' : 'Sonra bakmak için işaretle',
              icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border, color: marked ? context.c.primary : null),
              onPressed: () => setState(() => marked ? e.marked.remove(q.id) : e.marked.add(q.id)),
            ),
            TextButton.icon(
                onPressed: _palette,
                icon: const Icon(Icons.grid_view, size: 19),
                label: Text('${e.index + 1} / ${qs.length}')),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: PageWidth(
            child: Column(children: [
              Expanded(
                child: PageView.builder(
                  controller: pages,
                  itemCount: qs.length,
                  onPageChanged: (i) => setState(() => e.index = i),
                  itemBuilder: (_, i) => SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(qs[i].topic.title,
                          style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
                      const SizedBox(height: 8),
                      QuestionCard(
                        q: qs[i],
                        seed: e.seed,
                        selected: e.answers[qs[i].id],
                        reveal: false,
                        onSelect: (o) {
                          // Seçili şıkka yeniden dokunmak cevabı siler.
                          setState(() => e.answers[qs[i].id] == o
                              ? e.answers.remove(qs[i].id)
                              : e.answers[qs[i].id] = o);
                          AppStore.I.saveActiveExam(e);
                        },
                      ),
                    ]),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(children: [
                  Expanded(
                      child: OutlinedButton(
                          onPressed: e.index == 0 ? null : () => pages.jumpToPage(e.index - 1),
                          child: const Text('Önceki'))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: FilledButton(
                          onPressed: e.index == qs.length - 1
                              ? _askFinish
                              : () => pages.jumpToPage(e.index + 1),
                          child: Text(e.index == qs.length - 1 ? 'Sınavı bitir' : 'Sonraki'))),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.n, required this.answered, required this.marked, required this.current, required this.onTap});
  final int n;
  final bool answered, marked, current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Soru $n, ${answered ? 'cevaplı' : 'boş'}${marked ? ', işaretli' : ''}',
        excludeSemantics: true,
        child: Material(
          color: answered ? context.c.primary : context.c.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: current ? BorderSide(color: context.c.onSurface, width: 2.5) : BorderSide.none),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 48,
              height: 48,
              child: Stack(alignment: Alignment.center, children: [
                Text('$n',
                    textScaler: TextScaler.noScaling,
                    style: context.t.labelLarge!.copyWith(color: answered ? context.c.onPrimary : context.c.onSurface)),
                if (marked)
                  const Positioned(top: 2, right: 2, child: Icon(Icons.bookmark, size: 14, color: Color(0xFFE0A100))),
              ]),
            ),
          ),
        ),
      );
}

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.exam, required this.record});
  final ActiveExam exam;
  final ExamRecord record;

  @override
  Widget build(BuildContext context) {
    final r = record;
    final qs = AppStore.I.bank.resolve(exam.ids);
    final wrong = [for (final q in qs) if (exam.answers[q.id] != 0) q];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) {
        if (!did) _leave(context);
      },
      child: Scaffold(
        appBar: AppBar(
            title: const Text('Sınav sonucu'),
            leading: IconButton(
                tooltip: 'Kapat', icon: const Icon(Icons.close), onPressed: () => _leave(context))),
        body: SafeArea(
          child: PageWidth(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('${r.score}',
                    style: context.t.displaySmall!
                        .copyWith(fontSize: 72, height: 1, color: r.passed ? context.good : context.bad)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.passed ? 'Geçtin' : 'Bu sefer olmadı', style: context.t.headlineMedium),
                    Text(
                        r.passed
                            ? 'Geçme notu 70. ${r.correct - examPassCorrect} soru pay bıraktın.'
                            : 'Geçmek için ${examPassCorrect - r.correct} doğru daha gerekiyordu.',
                        style: context.t.bodyMedium),
                  ]),
                ),
              ]),
              const SizedBox(height: 16),
              RoadProgress(r.score / 100),
              const SizedBox(height: 12),
              Text('${r.correct} doğru, ${r.wrong} yanlış, ${r.blank} boş. Süre ${mmss(r.seconds)}.',
                  style: context.t.bodyLarge),
              const SizedBox(height: 20),
              Panel(
                child: Column(children: [
                  for (final t in Topic.values)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(children: [
                        Row(children: [
                          Expanded(child: Text(t.title, style: context.t.bodyLarge)),
                          Text('${r.byTopic[t]} / ${t.examCount}', style: context.t.titleMedium),
                        ]),
                        const SizedBox(height: 6),
                        Bar(r.byTopic[t]! / t.examCount,
                            color: r.byTopic[t]! / t.examCount >= .7 ? context.good : context.bad),
                      ]),
                    ),
                ]),
              ),
              const SizedBox(height: 20),
              if (wrong.isNotEmpty)
                FilledButton(
                    onPressed: () => push(
                        context, ReviewScreen(title: 'Yanlış ve boşlar', exam: exam, questions: wrong)),
                    child: Text('Yanlış ve boşları incele (${wrong.length})')),
              const SizedBox(height: 10),
              OutlinedButton(
                  onPressed: () =>
                      push(context, ReviewScreen(title: 'Bütün sorular', exam: exam, questions: qs)),
                  child: const Text('Bütün soruları incele')),
            ]),
          ),
        ),
      ),
    );
  }

  Future<void> _leave(BuildContext context) async {
    await Ads.afterSession(exam.ids.length);
    if (context.mounted) Navigator.of(context).pop();
  }
}

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key, required this.title, required this.exam, required this.questions});
  final String title;
  final ActiveExam exam;
  final List<Question> questions;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: PageWidth(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: questions.length,
              separatorBuilder: (_, _) => const Divider(height: 40),
              itemBuilder: (_, i) {
                final q = questions[i];
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(
                        child: Text('${exam.ids.indexOf(q.id) + 1}. soru, ${q.topic.title}',
                            style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant))),
                    QuestionActions(q),
                  ]),
                  QuestionCard(q: q, seed: exam.seed, selected: exam.answers[q.id], reveal: true),
                ]);
              },
            ),
          ),
        ),
      );
}
