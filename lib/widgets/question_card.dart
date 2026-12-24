import 'package:material_ui/material_ui.dart';

import '../core/haptics.dart';
import '../data/bank.dart';
import '../data/models.dart';
import '../theme.dart';
import 'common.dart';
import 'scene_view.dart';
import 'speak_button.dart';

const _letters = 'ABCD';

/// Soru metni, görsel ve dört şık. [reveal] true ise doğru/yanlış renkleri ve açıklama görünür.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.q,
    required this.seed,
    required this.selected,
    required this.reveal,
    this.onSelect,
    this.instantFeedback = false,
    this.solved = false,
  });

  final Question q;
  final int seed;
  final int? selected;
  final bool reveal;
  final ValueChanged<int>? onSelect;

  /// Alıştırmada titreşim cevabın doğruluğunu belli eder. Sınavda kapalı kalır.
  final bool instantFeedback;

  /// Kullanıcının cevabı değil, çözümü gösterilen soru (arama sonucu).
  final bool solved;

  void _tap(int original) {
    if (!instantFeedback) {
      Haptics.light();
    } else if (original == 0) {
      Haptics.success();
    } else {
      Haptics.error();
    }
    onSelect!(original);
  }

  @override
  Widget build(BuildContext context) {
    final order = optionOrder(q, seed);
    final correctLetter = _letters[order.indexOf(0)];
    final speech = [
      q.text,
      for (var i = 0; i < 4; i++) '${_letters[i]}: ${q.options[order[i]]}.',
      if (reveal) 'Doğru cevap $correctLetter. ${q.explanation}',
    ].join('\n');
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (q.scene != null) ...[
        Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SceneView(q.scene!, key: ValueKey('scene_${q.id}'), play: reveal))),
        const SizedBox(height: 14),
      ],
      if (q.sign != null) ...[
        Center(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFE9EDF2), borderRadius: BorderRadius.circular(14)),
            child: SignImage(q.sign!, size: 132),
          ),
        ),
        const SizedBox(height: 16),
      ],
      if (q.light != null) ...[
        Center(child: LightImage(q.light!, size: 72)),
        const SizedBox(height: 16),
      ],
      Text(q.text,
          style: context.t.bodyLarge!.copyWith(fontSize: 20, height: 1.4, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      Align(alignment: Alignment.centerLeft, child: SpeakButton(text: speech)),
      const SizedBox(height: 8),
      for (var i = 0; i < 4; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AnswerOption(
            letter: _letters[i],
            text: q.options[order[i]],
            state: _state(order[i]),
            dim: reveal && order[i] != 0 && order[i] != selected,
            onTap: onSelect == null ? null : () => _tap(order[i]),
          ),
        ),
      if (reveal) ...[
        const SizedBox(height: 4),
        Semantics(liveRegion: true, child: _Explanation(q: q, selected: selected, solved: solved, letter: correctLetter)),
      ],
    ]);
  }

  AnswerState _state(int original) {
    if (!reveal) return selected == original ? AnswerState.selected : AnswerState.idle;
    if (original == 0) return AnswerState.correct;
    if (selected == original) return AnswerState.wrong;
    return AnswerState.idle;
  }
}

class _Explanation extends StatelessWidget {
  const _Explanation({required this.q, required this.selected, required this.solved, required this.letter});
  final Question q;
  final int? selected;
  final bool solved;
  final String letter;

  @override
  Widget build(BuildContext context) {
    final right = selected == 0;
    final color = right ? context.good : context.bad;
    final title = solved ? 'Doğru cevap $letter' : selected == null ? 'Boş bırakıldı' : (right ? 'Doğru' : 'Yanlış');
    return Panel(
      color: Color.alphaBlend(color.withValues(alpha: .08), context.c.surfaceContainerLowest),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
                right
                    ? Icons.check_circle
                    : selected == null
                        ? Icons.remove_circle
                        : Icons.cancel,
                color: color,
                size: 22),
          ),
          const SizedBox(width: 8),
          Expanded(
              child: Text(right ? title : '$title. Doğru cevap $letter', style: context.t.titleMedium)),
        ]),
        const SizedBox(height: 8),
        Text(q.explanation, style: context.t.bodyLarge!.copyWith(fontSize: 16)),
      ]),
    );
  }
}

enum AnswerState { idle, selected, correct, wrong }

/// Harfli cevap şıkkı.
class AnswerOption extends StatelessWidget {
  const AnswerOption({super.key, required this.letter, required this.text, required this.state, required this.dim, this.onTap});
  final String letter, text;
  final AnswerState state;

  /// Cevaptan sonra seçilmemiş yanlış şıklar geri planda kalır.
  final bool dim;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      AnswerState.idle => null,
      AnswerState.selected => context.c.primary,
      AnswerState.correct => context.good,
      AnswerState.wrong => context.bad,
    };
    final ink = dim ? context.c.onSurfaceVariant : context.c.onSurface;
    return Semantics(
      button: onTap != null,
      selected: state == AnswerState.selected,
      label: switch (state) {
        AnswerState.correct => 'Doğru cevap',
        AnswerState.wrong => 'Seçtiğiniz yanlış cevap',
        _ => null,
      },
      child: Material(
        color: color == null
            ? context.c.surfaceContainerLowest
            : Color.alphaBlend(color.withValues(alpha: .13), context.c.surfaceContainerLowest),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
                color: color ?? (dim ? context.c.outlineVariant : context.c.outline), width: color == null ? 1 : 2)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(children: [
                switch (state) {
                  AnswerState.correct => Icon(Icons.check_circle, color: color, size: 32),
                  AnswerState.wrong => Icon(Icons.cancel, color: color, size: 32),
                  _ => Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle, color: color ?? context.c.surfaceContainerHighest),
                      // Harf dairenin içinde kalsın diye yazı boyutuyla büyümez; şık metni büyür.
                      child: Text(letter,
                          textScaler: TextScaler.noScaling,
                          style: context.t.titleMedium!
                              .copyWith(height: 1, color: color == null ? ink : context.c.onPrimary)),
                    ),
                },
                const SizedBox(width: 12),
                Expanded(child: Text(text, style: context.t.bodyLarge!.copyWith(height: 1.35, color: ink))),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
