import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/ads.dart';
import '../core/haptics.dart';
import '../core/review.dart';
import '../core/store.dart';
import '../data/bank.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/question_card.dart';
import 'practice.dart';

export 'exam_list.dart' show ExamIntro;

/// Sınav ekranı. Burada reklam gösterilmez.
class ExamScreen extends StatefulWidget {
  const ExamScreen(this.exam, {super.key});
  final ActiveExam exam;
  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

const _lastMinutes = 300;

enum _FinishChoice { finish, firstBlank }

class _ExamScreenState extends State<ExamScreen> with WidgetsBindingObserver {
  late final ActiveExam e = widget.exam;
  late final List<Question> qs = AppStore.I.bank.resolve(e.ids);
  late final PageController pages = PageController(initialPage: e.index);
  late final ValueNotifier<int> remaining = ValueNotifier(e.remaining);
  late final ExamClock clock = ExamClock(e.remaining);
  Timer? timer;

  /// Sınav bitti ya da duraklatılıp çıkıldı. Bundan sonra gelen dokunuş ve olaylar yok sayılır;
  /// yoksa ekran kapanırken bitmiş sınav yeniden kaydedilebilir.
  bool closed = false;

  int get blank => qs.length - e.answers.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (e.remaining > 0) {
      _start();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish(timeUp: true));
    }
  }

  void _start() {
    clock.start();
    _tick();
  }

  void _tick() {
    timer?.cancel();
    if (closed) return;
    final before = e.remaining;
    final s = clock.seconds;
    if (s <= 0) {
      _finish(timeUp: true);
      return;
    }
    if (s != before) {
      e.remaining = s;
      remaining.value = s;
      if (before > _lastMinutes && s <= _lastMinutes) Haptics.light();
      if (s ~/ 10 != before ~/ 10) _save();
    }
    timer = Timer(clock.untilNextSecond, _tick);
  }

  void _pause() {
    timer?.cancel();
    clock.pause();
    e.remaining = clock.seconds;
  }

  void _save() {
    if (!closed) AppStore.I.saveActiveExam(e);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (closed) return;
    if (state == AppLifecycleState.resumed) {
      _start();
    } else if (state != AppLifecycleState.inactive) {
      _pause();
      _save();
    }
  }

  @override
  void dispose() {
    closed = true;
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    pages.dispose();
    remaining.dispose();
    super.dispose();
  }

  void _finish({bool timeUp = false}) {
    if (closed || !mounted) return;
    closed = true;
    _pause();
    final rec = AppStore.I.finishExam(e);
    // Açık olan soru listesi ya da onay penceresi varsa önce onlar kapanır.
    final own = ModalRoute.of(context);
    Navigator.of(context)
      ..popUntil((r) => r == own || r.isFirst)
      ..pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ResultScreen(exam: e, record: rec, timeUp: timeUp),
        ),
      );
  }

  final _sinceTap = Stopwatch();
  String? _lastTap;

  void _select(Question q, int o) {
    if (closed) return;
    // Seçili şıkka yeniden dokunmak cevabı siler; hızlı çift dokunuş silme sayılmaz.
    final tap = '${q.id}/$o';
    if (_lastTap == tap && _sinceTap.elapsedMilliseconds < 500) return;
    _lastTap = tap;
    _sinceTap
      ..reset()
      ..start();
    setState(() {
      if (e.answers[q.id] == o) {
        e.answers.remove(q.id);
      } else {
        e.answers[q.id] = o;
      }
    });
    _save();
  }

  void _toggleMark(Question q) {
    if (closed) return;
    setState(() {
      if (!e.marked.remove(q.id)) e.marked.add(q.id);
    });
    _save();
  }

  void _jump(int i) {
    if (!closed && pages.hasClients) pages.jumpToPage(i);
  }

  Future<void> _askPause() async {
    if (closed) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: const Text('Sınav duraklatılsın mı?'),
        content: const Text('Cevapların ve kalan süren saklanır. İstediğin zaman kaldığın yerden sürdürebilirsin.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Sınava dön')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Duraklat ve çık')),
        ],
      ),
    );
    if (ok != true || closed || !mounted) return;
    _pause();
    _save();
    closed = true;
    Navigator.of(context).pop();
  }

  /// Gerçek e-sınavdaki gibi iki ayrı onay ister.
  Future<void> _askFinish() async {
    if (closed) return;
    final marked = e.marked.length;
    final choice = await showDialog<_FinishChoice>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: const Text('Sınavı bitirmek istiyor musun?'),
        content: Text(
          [
            blank > 0
                ? '$blank soru boş. Yanlışlar doğruyu götürmediği için boş bırakmak kazandırmaz.'
                : 'Bütün soruları cevapladın.',
            if (marked > 0) '$marked soruyu sonra bakmak için işaretledin.',
          ].join('\n\n'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Sınava dön')),
          if (blank > 0)
            TextButton(
              onPressed: () => Navigator.pop(c, _FinishChoice.firstBlank),
              child: const Text('İlk boş soruya git'),
            ),
          FilledButton(onPressed: () => Navigator.pop(c, _FinishChoice.finish), child: const Text('Evet, bitir')),
        ],
      ),
    );
    if (choice == null || closed || !mounted) return;
    if (choice == _FinishChoice.firstBlank) {
      final i = qs.indexWhere((q) => !e.answers.containsKey(q.id));
      if (i >= 0) _jump(i);
      return;
    }
    final sure = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: const Text('Son onay'),
        content: const Text('Sınavın sona erecek ve puanın hesaplanacak. Bundan sonra cevap değiştiremezsin.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Sınavı bitir')),
        ],
      ),
    );
    if (sure == true) _finish();
  }

  Future<void> _palette() async {
    if (closed) return;
    final r = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _Palette(exam: e, questions: qs),
    );
    if (r == null || closed || !mounted) return;
    if (r == _Palette.finish) {
      await _askFinish();
    } else {
      _jump(r);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = qs[e.index];
    final marked = e.marked.contains(q.id);
    final last = e.index == qs.length - 1;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) {
        if (!did) _askPause();
      },
      child: Scaffold(
        appBar: AppBar(
          title: ValueListenableBuilder(
            valueListenable: remaining,
            builder: (_, r, _) => FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                mmss(r),
                semanticsLabel: 'Kalan süre ${r ~/ 60} dakika',
                style: context.t.titleLarge!.copyWith(
                  color: r <= _lastMinutes ? context.bad : null,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          actions: [
            IconButton(
              tooltip: marked ? 'İşareti kaldır' : 'Sonra bakmak için işaretle',
              icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border, color: marked ? context.c.primary : null),
              onPressed: () => _toggleMark(q),
            ),
            TextButton.icon(
              onPressed: _palette,
              icon: const Icon(Icons.grid_view, size: 19),
              label: Text('${e.index + 1} / ${qs.length}', semanticsLabel: 'Soru listesi, ${e.index + 1}. soru'),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: PageWidth(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: ValueListenableBuilder(
                    valueListenable: remaining,
                    builder: (context, r, _) {
                      // Son beş dakikaya girince aynı satırda kısa süre görünür; ekran kaymaz.
                      final warn = r <= _lastMinutes && r > _lastMinutes - 12;
                      final style = context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant);
                      return Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              liveRegion: warn,
                              child: Text(
                                warn ? 'Son 5 dakika' : q.topic.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: warn ? style.copyWith(color: context.bad, fontWeight: FontWeight.w600) : style,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(blank == 0 ? 'Hepsi cevaplı' : '$blank boş', style: style),
                        ],
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Bar(e.answers.length / qs.length, height: 4),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: pages,
                    itemCount: qs.length,
                    onPageChanged: (i) {
                      if (!closed) setState(() => e.index = i);
                    },
                    itemBuilder: (_, i) => SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: QuestionCard(
                        q: qs[i],
                        seed: e.seed,
                        selected: e.answers[qs[i].id],
                        reveal: false,
                        onSelect: (o) => _select(qs[i], o),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: e.index == 0 ? null : () => _jump(e.index - 1),
                          child: const Text('Önceki'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: last ? _askFinish : () => _jump(e.index + 1),
                          child: Text(last ? 'Sınavı bitir' : 'Sonraki', textAlign: TextAlign.center),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _Filter { all, blank, marked }

/// Derslere göre soru ızgarası. Seçilen sorunun sırasını ya da [finish] değerini döndürür.
class _Palette extends StatefulWidget {
  const _Palette({required this.exam, required this.questions});
  static const finish = -1;

  final ActiveExam exam;
  final List<Question> questions;

  @override
  State<_Palette> createState() => _PaletteState();
}

class _PaletteState extends State<_Palette> {
  _Filter filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final e = widget.exam;
    final qs = widget.questions;
    bool answered(int i) => e.answers.containsKey(qs[i].id);
    bool marked(int i) => e.marked.contains(qs[i].id);
    final shown = [
      for (var i = 0; i < qs.length; i++)
        if (switch (filter) {
          _Filter.all => true,
          _Filter.blank => !answered(i),
          _Filter.marked => marked(i),
        })
          i,
    ];
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .75),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final (f, label) in [
                      (_Filter.all, 'Tümü ${qs.length}'),
                      (_Filter.blank, 'Boş ${qs.length - e.answers.length}'),
                      (_Filter.marked, 'İşaretli ${e.marked.length}'),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: filter == f,
                        onSelected: (_) => setState(() => filter = f),
                      ),
                  ],
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (shown.isEmpty)
                        Text(
                          filter == _Filter.blank ? 'Boş soru kalmadı.' : 'İşaretlediğin soru yok.',
                          style: context.t.bodyLarge,
                        ),
                      for (final t in examTopicOrder)
                        if (shown.any((i) => qs[i].topic == t)) ...[
                          Text(t.title, style: context.t.titleMedium),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final i in shown)
                                if (qs[i].topic == t)
                                  _Cell(
                                    n: i + 1,
                                    answered: answered(i),
                                    marked: marked(i),
                                    current: i == e.index,
                                    onTap: () => Navigator.pop(context, i),
                                  ),
                            ],
                          ),
                          const SizedBox(height: 18),
                        ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, _Palette.finish),
                  child: const Text('Sınavı bitir'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.n,
    required this.answered,
    required this.marked,
    required this.current,
    required this.onTap,
  });
  final int n;
  final bool answered, marked, current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: current,
    onTap: onTap,
    label: 'Soru $n, ${answered ? 'cevaplı' : 'boş'}${marked ? ', işaretli' : ''}',
    excludeSemantics: true,
    child: Material(
      color: answered ? context.c.primary : context.c.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: current ? BorderSide(color: context.c.onSurface, width: 2.5) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                '$n',
                textScaler: TextScaler.noScaling,
                style: context.t.labelLarge!.copyWith(color: answered ? context.c.onPrimary : context.c.onSurface),
              ),
              if (marked)
                const Positioned(top: 2, right: 2, child: Icon(Icons.bookmark, size: 14, color: Color(0xFFE0A100))),
            ],
          ),
        ),
      ),
    ),
  );
}

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.exam, required this.record, this.timeUp = false});
  final ActiveExam exam;
  final ExamRecord record;

  /// Sınav süre dolduğu için kendiliğinden bittiyse true.
  final bool timeUp;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool leaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.record.passed && widget.record.kind != ExamKind.mini) {
      // Sonuç okunsun diye kısa bir süre beklenir; ekrandan çıkan kullanıcıya sorulmaz.
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted && !leaving) AppReview.afterPassedExam();
      });
    }
  }

  Future<void> _leave() async {
    if (leaving) return;
    leaving = true;
    await Ads.afterSession(widget.exam.total);
    if (mounted) Navigator.of(context).pop();
  }

  String _comparison(ExamRecord prev) {
    final r = widget.record;
    final what = switch (r.kind) {
      ExamKind.sabit || ExamKind.gunun when prev.kind == r.kind && prev.no == r.no => '${r.title} için önceki sonucuna göre',
      ExamKind.mini => 'Bir önceki mini sınavına göre',
      _ => 'Bir önceki denemene göre',
    };
    final d = r.score - prev.score;
    if (d == 0) return '$what puanın değişmedi.';
    return '$what ${d.abs()} puan ${d > 0 ? 'yukarıdasın' : 'aşağıdasın'} (önceki puan ${prev.score}).';
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.record;
    final exam = widget.exam;
    final store = AppStore.I;
    final qs = store.bank.resolve(exam.ids);
    final missed = [
      for (final q in qs)
        if (exam.answers[q.id] != 0) q,
    ];
    final prev = store.previousExam(r);

    final totals = {for (final t in Topic.values) t: qs.where((q) => q.topic == t).length};
    double ratio(Topic t) => totals[t] == 0 ? 1 : (r.byTopic[t] ?? 0) / totals[t]!;
    final weak = Topic.values.reduce((a, b) => ratio(b) < ratio(a) ? b : a);
    final spare = r.correct - r.passCorrect;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) {
        if (!did) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('${r.title} sonucu'),
          leading: IconButton(tooltip: 'Kapat', icon: const Icon(Icons.close), onPressed: _leave),
        ),
        body: SafeArea(
          child: PageWidth(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (widget.timeUp) ...[
                  Panel(
                    color: context.c.primaryContainer,
                    child: Text(
                      'Süre doldu. O ana kadarki cevapların değerlendirildi.',
                      style: context.t.bodyMedium!.copyWith(color: context.c.onPrimaryContainer),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${r.score}',
                      semanticsLabel: '100 üzerinden ${r.score} puan',
                      style: context.t.displaySmall!.copyWith(
                        fontSize: 72,
                        height: 1,
                        color: r.passed ? context.good : context.bad,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.passed ? 'Geçtin' : 'Bu sefer olmadı', style: context.t.headlineMedium),
                          Text(
                            spare > 0
                                ? 'Geçme sınırının $spare doğru üstündesin.'
                                : spare == 0
                                ? 'Tam geçme sınırındasın.'
                                : 'Geçmek için ${-spare} doğru daha gerekiyordu.',
                            style: context.t.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                RoadProgress(r.score / 100),
                const SizedBox(height: 12),
                Text(
                  '${r.correct} doğru, ${r.wrong} yanlış, ${r.blank} boş. Süre ${mmss(r.seconds)}.',
                  style: context.t.bodyLarge,
                ),
                if (prev != null) ...[const SizedBox(height: 4), Text(_comparison(prev), style: context.t.bodyLarge)],
                const SizedBox(height: 20),
                Panel(
                  child: Column(
                    children: [
                      for (final t in examTopicOrder)
                        if (totals[t]! > 0)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: Text(t.title, style: context.t.bodyLarge)),
                                    Text('${r.byTopic[t] ?? 0} / ${totals[t]}', style: context.t.titleMedium),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Bar(ratio(t), color: ratio(t) >= .7 ? context.good : context.bad),
                              ],
                            ),
                          ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (missed.isNotEmpty) ...[
                  FilledButton(
                    onPressed: () =>
                        push(context, ReviewScreen(title: 'Yanlış ve boşlar', exam: exam, questions: missed)),
                    child: Text('Yanlış ve boşları incele (${missed.length})', textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () => push(context, PracticeScreen(title: 'Yanlışları tekrar', questions: missed)),
                    child: const Text('Yanlış ve boşları yeniden çöz', textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: 10),
                ],
                if (ratio(weak) < .8) ...[
                  OutlinedButton.icon(
                    onPressed: () => push(
                      context,
                      PracticeScreen(
                        title: weak.title,
                        questions: QuestionBank.pick(store.bank.of(weak), 20, Random(), store.seenCount),
                      ),
                    ),
                    icon: Icon(topicIcon(weak)),
                    label: Text('En zayıf dersini çalış: ${weak.title}', textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: 10),
                ],
                OutlinedButton(
                  onPressed: () => push(context, ReviewScreen(title: 'Bütün sorular', exam: exam, questions: qs)),
                  child: const Text('Bütün soruları incele'),
                ),
                const SizedBox(height: 20),
                const InlineAd(),
              ],
            ),
          ),
        ),
      ),
    );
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
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${exam.ids.indexOf(q.id) + 1}. soru, ${q.topic.title}',
                        style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant),
                      ),
                    ),
                    QuestionActions(q),
                  ],
                ),
                QuestionCard(q: q, seed: exam.seed, selected: exam.answers[q.id], reveal: true),
              ],
            );
          },
        ),
      ),
    ),
  );
}
