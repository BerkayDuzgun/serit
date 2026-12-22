import 'package:material_ui/material_ui.dart';

import '../data/lessons.dart';
import '../data/lights.dart';
import '../data/signs.dart';
import '../theme.dart';
import 'common.dart';
import 'scene_view.dart';

/// Ders ve rehber metni: başlık, madde, not ve aradaki görseller.
class LessonBody extends StatelessWidget {
  const LessonBody({super.key, required this.blocks, this.visuals = const {}});
  final List<Block> blocks;
  final Map<int, LessonVisual> visuals;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i <= blocks.length; i++) ...[
          if (visuals[i] != null) _Visual(visuals[i]!),
          if (i < blocks.length) _block(context, blocks[i]),
        ],
      ]);

  Widget _block(BuildContext context, Block b) {
    final (type, text) = b;
    return switch (type) {
      BlockType.heading => Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 6),
          child: Semantics(header: true, child: Text(text, style: context.t.titleLarge))),
      BlockType.text => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4), child: Text(text, style: context.t.bodyLarge)),
      BlockType.bullet => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(top: 11, right: 12),
              child: Container(width: 12, height: 4, color: context.dark ? Yol.sari : context.c.primary),
            ),
            Expanded(child: Text(text, style: context.t.bodyLarge)),
          ])),
      BlockType.note => Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Panel(
              color: context.c.primaryContainer,
              child: Text(text, style: context.t.bodyLarge!.copyWith(color: context.c.onPrimaryContainer)))),
    };
  }
}

class _Visual extends StatelessWidget {
  const _Visual(this.v);
  final LessonVisual v;

  static String _signName(String id) => trafficSigns.where((s) => s.id == id).map((s) => s.name).firstOrNull ?? id;
  static String _lightName(String id) => dashLights.where((l) => l.id == id).map((l) => l.name).firstOrNull ?? id;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: v.type == VisualType.scene
            ? Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420), child: _Scene(v.ids.first)))
            : Wrap(spacing: 12, runSpacing: 12, children: [
                for (final id in v.ids)
                  SizedBox(
                    width: 132,
                    child: Column(children: [
                      if (v.type == VisualType.sign)
                        Container(
                          width: 132,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                              color: const Color(0xFFE9EDF2), borderRadius: BorderRadius.circular(14)),
                          child: ExcludeSemantics(child: SignImage(id, size: 84)),
                        )
                      else
                        ExcludeSemantics(child: LightImage(id)),
                      const SizedBox(height: 6),
                      Text(v.type == VisualType.sign ? _signName(id) : _lightName(id),
                          textAlign: TextAlign.center, style: context.t.bodyMedium),
                    ]),
                  ),
              ]),
      );
}

/// Okuyan kişi hazır olunca başlatır; derse girer girmez ekran dışında oynayıp bitmez.
class _Scene extends StatefulWidget {
  const _Scene(this.id);
  final String id;

  @override
  State<_Scene> createState() => _SceneState();
}

class _SceneState extends State<_Scene> {
  bool _play = false;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SceneView(widget.id, play: _play),
        if (!_play)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
                onPressed: () => setState(() => _play = true),
                icon: const Icon(Icons.play_arrow, size: 20),
                label: const Text('Geçiş sırasını izle')),
          ),
      ]);
}
