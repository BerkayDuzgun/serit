import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/bank.dart';
import '../data/models.dart';
import '../theme.dart';
import 'common.dart';
import 'scene_view.dart';

/// Soru metni, görsel ve dört şık. [reveal] true ise doğru/yanlış renkleri ve açıklama görünür.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.q,
    required this.seed,
    required this.selected,
    required this.reveal,
    this.onSelect,
  });

  final Question q;
  final int seed;
  final int? selected;
  final bool reveal;
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) {
    final order = optionOrder(q, seed);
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
      Text(q.text, style: context.t.bodyLarge!.copyWith(fontSize: 19, fontWeight: FontWeight.w600)),
      const SizedBox(height: 16),
      for (var i = 0; i < 4; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _Option(
            letter: 'ABCD'[i],
            text: q.options[order[i]],
            state: _state(order[i]),
            onTap: onSelect == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onSelect!(order[i]);
                  },
          ),
        ),
      if (reveal) ...[
        const SizedBox(height: 4),
        Semantics(
          liveRegion: true,
          child: Panel(
            color: context.c.primaryContainer,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  selected == null
                      ? 'Boş bırakıldı'
                      : selected == 0
                          ? 'Doğru'
                          : 'Yanlış',
                  style: context.t.titleMedium!.copyWith(color: context.c.onPrimaryContainer)),
              const SizedBox(height: 4),
              Text(q.explanation, style: context.t.bodyMedium!.copyWith(color: context.c.onPrimaryContainer)),
            ]),
          ),
        ),
      ],
    ]);
  }

  _OptState _state(int original) {
    if (!reveal) return selected == original ? _OptState.selected : _OptState.idle;
    if (original == 0) return _OptState.correct;
    if (selected == original) return _OptState.wrong;
    return _OptState.idle;
  }
}

enum _OptState { idle, selected, correct, wrong }

class _Option extends StatelessWidget {
  const _Option({required this.letter, required this.text, required this.state, this.onTap});
  final String letter, text;
  final _OptState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      _OptState.idle => null,
      _OptState.selected => context.c.primary,
      _OptState.correct => context.good,
      _OptState.wrong => context.bad,
    };
    return Semantics(
      button: onTap != null,
      selected: state == _OptState.selected,
      label: switch (state) {
        _OptState.correct => 'Doğru cevap',
        _OptState.wrong => 'Seçtiğiniz yanlış cevap',
        _ => null,
      },
      child: Material(
        color: color == null
            ? context.c.surfaceContainerLowest
            : Color.alphaBlend(color.withValues(alpha: .13), context.c.surfaceContainerLowest),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: color ?? context.c.outlineVariant, width: color == null ? 1 : 2)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                SizedBox(
                  width: 28,
                  child: switch (state) {
                    _OptState.correct => Icon(Icons.check_circle, color: color, size: 24),
                    _OptState.wrong => Icon(Icons.cancel, color: color, size: 24),
                    _ => Text(letter,
                        style: context.t.titleMedium!.copyWith(color: color ?? context.c.onSurfaceVariant)),
                  },
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(text, style: context.t.bodyLarge)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
