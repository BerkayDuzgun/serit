import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/ads.dart';
import '../core/haptics.dart';
import '../core/store.dart';
import '../data/bank.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/question_card.dart';
import 'practice.dart';

const rushSeconds = 60;

/// Levha turu: bir dakikada olabildiğince çok levha tanınır.
///
/// Acele cevaplar yanlışlar listesine ve geçme tahminine işlenmez; yalnızca rekor saklanır.
class SignRushScreen extends StatefulWidget {
  const SignRushScreen({super.key, this.elapsed});

  /// Testler için süre ölçer.
  final Duration Function()? elapsed;

  @override
  State<SignRushScreen> createState() => _SignRushScreenState();
}

enum _Phase { intro, playing, done }

class _SignRushScreenState extends State<SignRushScreen> with WidgetsBindingObserver {
  _Phase phase = _Phase.intro;
  List<Question> queue = const [];
  final wrong = <Question>[];
  int i = 0, correct = 0, seed = 0;
  int? selected;
  bool record = false, leaving = false;
  late ExamClock clock;
  Timer? tick, next;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    tick?.cancel();
    next?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (phase != _Phase.playing) return;
    if (state == AppLifecycleState.resumed) {
      clock.start();
      _schedule();
    } else {
      clock.pause();
      tick?.cancel();
    }
  }

  void _start() {
    final r = Random();
    setState(() {
      phase = _Phase.playing;
      queue = AppStore.I.bank.all.where((q) => q.id.startsWith('lv_')).toList()..shuffle(r);
      seed = r.nextInt(1 << 30);
      wrong.clear();
      i = correct = 0;
      selected = null;
      record = false;
      clock = ExamClock(rushSeconds, elapsed: widget.elapsed)..start();
    });
    _schedule();
  }

  void _schedule() {
    tick?.cancel();
    tick = Timer(clock.untilNextSecond, () {
      if (!mounted) return;
      if (clock.left == Duration.zero) return _finish();
      setState(() {});
      _schedule();
    });
  }

  void _select(int o) {
    if (selected != null || phase != _Phase.playing) return;
    final ok = o == 0;
    ok ? Haptics.success() : Haptics.error();
    setState(() {
      selected = o;
      ok ? correct++ : wrong.add(queue[i]);
    });
    // Yanlışta doğru cevabı görecek kadar beklenir.
    next = Timer(Duration(milliseconds: ok ? 300 : 1400), () {
      if (!mounted || phase != _Phase.playing) return;
      if (i + 1 >= queue.length) return _finish();
      setState(() {
        i++;
        selected = null;
      });
    });
  }

  void _finish() {
    tick?.cancel();
    next?.cancel();
    clock.pause();
    final asked = correct + wrong.length;
    setState(() {
      phase = _Phase.done;
      record = AppStore.I.recordRush(correct);
    });
    if (asked > 0) AppStore.I.sessionFinished(asked);
  }

  Future<void> _close() async {
    if (leaving) return;
    leaving = true;
    await Ads.afterSession();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => switch (phase) {
        _Phase.intro => _intro(context),
        _Phase.playing => _play(context),
        _Phase.done => _result(context),
      };

  Widget _intro(BuildContext context) {
    final best = AppStore.I.rushBest;
    return Scaffold(
      appBar: AppBar(title: const Text('Levha turu')),
      body: SafeArea(
        child: PageWidth(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
            RoadCard(action: 'Başla', onAction: _start, children: [
              Text('$rushSeconds saniyede kaç levha?',
                  style: context.t.headlineMedium!.copyWith(color: Yol.cizgi)),
              const SizedBox(height: 10),
              Text(best == 0 ? 'Levhaya bak, anlamını seç. Yanlışta doğrusu kısa süre görünür.' : 'Rekorun $best doğru.',
                  style: context.t.bodyLarge!.copyWith(color: Yol.cizgiSoluk)),
            ]),
            const SizedBox(height: 12),
            Text('Buradaki yanlışlar tekrar listene eklenmez, geçme tahminini de değiştirmez.',
                style: context.t.bodyMedium),
          ]),
        ),
      ),
    );
  }

  Widget _play(BuildContext context) {
    final q = queue[i];
    final left = clock.seconds;
    final order = optionOrder(q, seed);
    return Scaffold(
      appBar: AppBar(title: Text('$correct doğru'), actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Text(mmss(left),
              semanticsLabel: '$left saniye kaldı',
              style: context.t.titleLarge!.copyWith(color: left <= 10 ? context.bad : null)),
        ),
      ]),
      body: SafeArea(
        child: PageWidth(
          child: ListView(
            key: ValueKey(q.id),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Bar(left / rushSeconds, color: left <= 10 ? context.bad : null),
              const SizedBox(height: 16),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration:
                      BoxDecoration(color: const Color(0xFFE9EDF2), borderRadius: BorderRadius.circular(14)),
                  child: SignImage(q.sign!, size: 132),
                ),
              ),
              const SizedBox(height: 16),
              for (final (k, o) in order.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AnswerOption(
                    letter: 'ABCD'[k],
                    text: q.options[o],
                    state: selected == null
                        ? AnswerState.idle
                        : o == 0
                            ? AnswerState.correct
                            : o == selected
                                ? AnswerState.wrong
                                : AnswerState.idle,
                    dim: selected != null && o != 0 && o != selected,
                    onTap: selected == null ? () => _select(o) : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _result(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Levha turu'), automaticallyImplyLeading: false),
        body: SafeArea(
          child: PageWidth(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
              RoadCard(children: [
                Text('$correct levha tanıdın',
                    style: context.t.displaySmall!.copyWith(fontSize: 34, color: Yol.cizgi)),
                const SizedBox(height: 10),
                Text(record ? 'Yeni rekor!' : AppStore.I.rushBest == 0 ? 'Yeniden dene, levhalara çabuk alışırsın.' : 'Rekorun ${AppStore.I.rushBest} doğru.',
                    style: context.t.bodyLarge!.copyWith(color: record ? Yol.sari : Yol.cizgiSoluk)),
              ]),
              const SizedBox(height: 16),
              FilledButton(onPressed: _start, child: const Text('Yeniden oyna')),
              if (wrong.isNotEmpty) ...[
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
                      builder: (_) => PracticeScreen(title: 'Levha turu yanlışları', questions: List.of(wrong)))),
                  child: const Text('Yanlışları süresiz çöz', textAlign: TextAlign.center),
                ),
              ],
              const SizedBox(height: 10),
              OutlinedButton(onPressed: _close, child: const Text('Bitir')),
              const SizedBox(height: 36),
              const InlineAd(),
              if (wrong.isNotEmpty) ...[
                const SectionTitle('Karıştırdıkların'),
                Panel(
                  padding: EdgeInsets.zero,
                  child: Column(children: [
                    for (final (k, q) in wrong.indexed) ...[
                      if (k > 0) const Divider(),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(children: [
                          SignImage(q.sign!, size: 48),
                          const SizedBox(width: 12),
                          Expanded(child: Text(q.options[0], style: context.t.titleMedium)),
                        ]),
                      ),
                    ],
                  ]),
                ),
              ],
            ]),
          ),
        ),
      );
}
