import 'package:material_ui/material_ui.dart';

import '../core/ads.dart';
import '../core/fold.dart';
import '../core/store.dart';
import '../data/lessons.dart';
import '../data/lights.dart';
import '../data/models.dart';
import '../data/signs.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/question_card.dart';
import 'practice.dart';
import 'signs.dart';
import 'study.dart';

/// Bütün levhalarda, göstergelerde, derslerde ve sorularda çevrimdışı arama.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Ara')),
        body: const SafeArea(child: PageWidth(child: _Search())),
      );
}

enum _Kind {
  sign('Levhalar'),
  light('Araç göstergeleri'),
  lesson('Dersler'),
  question('Sorular');

  const _Kind(this.title);
  final String title;
}

/// Bir gruptan ilk açılışta gösterilen sonuç sayısı.
const _firstShown = 5;

const _examples = ['takip mesafesi', 'kanama', 'hararet', 'şerit değiştirme', 'park', 'far'];

class _Search extends StatefulWidget {
  const _Search();
  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  final input = TextEditingController();
  final expanded = <_Kind>{};
  List<Lesson> _lessons = const [];
  List<String> words = const [];

  // Arama metinleri bir kez sadeleştirilir; her tuşta yeniden hesaplanmaz.
  // Levha soruları burada yok: aynı bilgi levhaların kendisinde aranıyor.
  late final _questions = [
    for (final q in AppStore.I.bank.all)
      if (q.sub != 'levha') (q, foldTr('${q.text} ${q.options.first} ${q.explanation}'), foldTr(q.text)),
  ];
  late final _signs = [for (final s in trafficSigns) (s, foldTr('${s.name} ${s.description}'))];
  late final _lights = [for (final l in dashLights) (l, foldTr('${l.name} ${l.description}'))];
  late final _lessonTexts = [
    for (final l in _lessons) (l, foldTr('${l.title} ${l.blocks.map((b) => b.$2).join(' ')}')),
  ];

  @override
  void initState() {
    super.initState();
    lessons.then((l) {
      if (mounted) setState(() => _lessons = l);
    }, onError: (Object e) => debugPrint('Dersler okunamadı: $e'));
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  void _changed(String text) => setState(() {
        final w = searchWords(text);
        words = w.join().length < 2 ? const [] : w;
        expanded.clear();
      });

  void _use(String text) {
    input.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    _changed(text);
  }

  @override
  Widget build(BuildContext context) {
    final results = _results();
    final total = results.values.fold(0, (n, l) => n + l.length);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: TextField(
          controller: input,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _changed,
          decoration: InputDecoration(
            hintText: 'Soru, ders veya levha ara',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: input.text.isEmpty
                ? null
                : IconButton(tooltip: 'Aramayı temizle', icon: const Icon(Icons.close), onPressed: () => _use('')),
            filled: true,
            fillColor: context.c.surfaceContainerLowest,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
      ),
      Expanded(
        child: words.isEmpty
            ? _start(context)
            : total == 0
                ? _nothing(context)
                : _list(context, results),
      ),
    ]);
  }

  Widget _start(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          Text('Aklına takılan kelimeyi yaz. Büyük harf ve Türkçe harf farkı önemli değil.',
              style: context.t.bodyLarge),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final e in _examples) ActionChip(label: Text(e), onPressed: () => _use(e)),
          ]),
        ],
      );

  Widget _nothing(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          Text('Sonuç bulunamadı', style: context.t.titleLarge),
          const SizedBox(height: 6),
          Text('Daha kısa yaz veya tek kelimeyle dene.', style: context.t.bodyLarge),
        ],
      );

  Widget _list(BuildContext context, Map<_Kind, List<WidgetBuilder>> results) => CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          for (final MapEntry(key: kind, value: found) in results.entries)
            if (found.isNotEmpty) ..._section(context, kind, found),
          const SliverToBoxAdapter(
            key: ValueKey('reklam'),
            child: Padding(padding: EdgeInsets.fromLTRB(16, 20, 16, 16), child: InlineAd()),
          ),
        ],
      );

  List<Widget> _section(BuildContext context, _Kind kind, List<WidgetBuilder> found) {
    final all = expanded.contains(kind) || found.length <= _firstShown;
    return [
      SliverToBoxAdapter(
        key: ValueKey('$kind başlık'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Semantics(header: true, child: Text('${kind.title} (${found.length})', style: context.t.titleLarge)),
        ),
      ),
      SliverPadding(
        key: ValueKey(kind),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.separated(
          itemCount: all ? found.length : _firstShown,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) => found[i](context),
        ),
      ),
      if (!all)
        SliverToBoxAdapter(
          key: ValueKey('$kind tümü'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: OutlinedButton(
              onPressed: () => setState(() => expanded.add(kind)),
              child: Text('Tümünü göster (${found.length})'),
            ),
          ),
        ),
    ];
  }

  Map<_Kind, List<WidgetBuilder>> _results() {
    if (words.isEmpty) return const {};
    final w = words;
    // Önce soru metninde geçenler, sonra yalnızca cevapta veya açıklamada geçenler.
    final found = [for (final q in _questions) if (matchesAll(q.$2, w)) q];
    final ordered = [
      ...found.where((q) => matchesAll(q.$3, w)),
      ...found.where((q) => !matchesAll(q.$3, w)),
    ];
    return {
      _Kind.sign: [
        for (final (s, text) in _signs)
          if (matchesAll(text, w))
            (context) => _Result(
                  image: SignImage(s.id, size: 56, label: s.name),
                  title: s.name,
                  text: s.description,
                  words: w,
                  onTap: () => showSignDetail(context, s),
                ),
      ],
      _Kind.light: [
        for (final (l, text) in _lights)
          if (matchesAll(text, w))
            (_) => _Result(
                  image: LightImage(l.id, size: 36, label: l.name),
                  title: l.name,
                  text: l.description,
                  words: w,
                ),
      ],
      _Kind.lesson: [
        if (_lessons.isNotEmpty)
          for (final (l, text) in _lessonTexts)
            if (matchesAll(text, w))
              (context) => _Result(
                    label: l.topic.title,
                    title: l.title,
                    text: _lessonLine(l, w),
                    words: w,
                    onTap: () => push(context, LessonScreen(l)),
                  ),
      ],
      _Kind.question: [
        for (final (q, _, _) in ordered)
          (context) => _Result(
                label: q.topic.title,
                title: q.text,
                text: '${q.options.first}. ${q.explanation}',
                words: w,
                onTap: () => push(context, SolvedQuestionScreen(q)),
              ),
      ],
    };
  }

  /// Dersin, aranan kelimelerin en çoğunu içeren satırı.
  String _lessonLine(Lesson l, List<String> words) {
    var best = '', most = 0;
    for (final (_, text) in l.blocks) {
      final f = foldTr(text);
      final n = words.where(f.contains).length;
      if (n > most) (best, most) = (text, n);
    }
    return best;
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.title, required this.text, required this.words, this.label, this.image, this.onTap});
  final String title, text;
  final List<String> words;
  final String? label;
  final Widget? image;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Panel(
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (image != null) ...[image!, const SizedBox(width: 14)],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (label != null)
                Text(label!, style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
              _Marked(title, words, style: context.t.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
              if (text.isNotEmpty) ...[
                const SizedBox(height: 4),
                _Marked(excerpt(text, words), words, style: context.t.bodyMedium!, maxLines: 3),
              ],
            ]),
          ),
        ]),
      );
}

/// Eşleşen bölümleri vurgulanan metin.
class _Marked extends StatelessWidget {
  const _Marked(this.text, this.words, {required this.style, this.maxLines});
  final String text;
  final List<String> words;
  final TextStyle style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final mark = TextStyle(
        fontWeight: FontWeight.w700,
        color: context.c.onPrimaryContainer,
        backgroundColor: context.c.primaryContainer);
    final spans = <TextSpan>[];
    var at = 0;
    for (final (start, end) in matchRanges(text, words)) {
      if (start > at) spans.add(TextSpan(text: text.substring(at, start)));
      spans.add(TextSpan(text: text.substring(start, end), style: mark));
      at = end;
    }
    if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
    return Text.rich(TextSpan(children: spans),
        style: style, maxLines: maxLines, overflow: maxLines == null ? null : TextOverflow.ellipsis);
  }
}

/// Aramadan açılan soru: doğru cevabı ve açıklamasıyla görünür, çalışma kaydına işlenmez.
class SolvedQuestionScreen extends StatelessWidget {
  const SolvedQuestionScreen(this.q, {super.key});
  final Question q;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(q.topic.title), actions: [QuestionActions(q), const SizedBox(width: 4)]),
        body: SafeArea(
          child: PageWidth(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: QuestionCard(q: q, seed: 0, selected: 0, reveal: true),
            ),
          ),
        ),
      );
}
