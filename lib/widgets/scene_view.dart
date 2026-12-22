import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

import '../data/scenes.dart';
import 'common.dart';
import 'scene_paint.dart';

/// Animasyonlu trafik sahnesi. Cevaptan önce durumu gösterir (varsa kısa girişi bir kez oynatır);
/// [play] true olunca doğru davranış canlanır. Hareket bitince kare durur, pil harcanmaz.
class SceneView extends StatefulWidget {
  const SceneView(this.id, {super.key, this.play = false});
  final String id;
  final bool play;

  @override
  State<SceneView> createState() => _SceneViewState();
}

class _SceneViewState extends State<SceneView> with SingleTickerProviderStateMixin {
  late final RoadScene scene = scenes[widget.id]!;
  late final AnimationController ac;
  Film? film;
  List<Track> tracks = const [];
  List<PathMetric> paths = const [];

  /// Soru anının animasyondaki yeri (0 ile 1 arası).
  double mark = 0;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final s = scene;
    var seconds = 1.7 * crossingSteps(s);
    if (s is Film) {
      film = s;
      seconds = s.intro + s.length;
      mark = s.intro / seconds;
      tracks = [for (final m in s.cast) Track(m)];
    } else {
      paths = [for (final a in s.actors) actorPath(s, a)];
    }
    ac = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (seconds * 1000).round()),
      // Hareketi azalt ayarı aşağıda ayrıca ele alınır.
      animationBehavior: AnimationBehavior.preserve,
    );
  }

  /// Hareketi azalt ayarı açıksa sahne kendiliğinden oynamaz; istenirse düğmeyle izlenir.
  bool get _calm => MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    widget.play ? _answer() : _intro();
  }

  @override
  void didUpdateWidget(SceneView old) {
    super.didUpdateWidget(old);
    if (widget.play && !old.play) _answer();
    if (!widget.play && old.play) ac.value = mark;
  }

  void _intro() {
    if (mark == 0) return;
    if (_calm) {
      ac.value = mark;
    } else {
      ac.animateTo(mark);
    }
  }

  void _answer() {
    if (_calm) {
      // Zaman çizelgeli sahnede son durum, sıralı sahnede sıra numaraları görünür.
      if (film != null) ac.value = 1;
    } else if (film != null) {
      ac.animateTo(1);
    } else {
      ac.forward(from: 0);
    }
  }

  void _replay() {
    ac.value = 0;
    ac.animateTo(widget.play ? 1 : mark);
  }

  @override
  void dispose() {
    ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = film;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Semantics(
        label: _describe(scene, widget.play),
        image: true,
        excludeSemantics: true,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: sceneW / sceneH,
            child: FittedBox(
              fit: BoxFit.fill,
              child: SizedBox(
                width: sceneW,
                height: sceneH,
                child: Stack(children: [
                  Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _StagePainter(scene)))),
                  if (f != null)
                    for (final p in f.stage)
                      if (p is Post)
                        Positioned(
                          left: sceneW / 2 + p.x - p.size / 2,
                          top: sceneH / 2 + p.y - p.size / 2,
                          child: SignImage(p.id, size: p.size),
                        ),
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(painter: _MotionPainter(scene, tracks, paths, ac, widget.play)),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
      if (widget.play || mark > 0)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
              onPressed: _replay,
              icon: const Icon(Icons.replay, size: 18),
              label: Text(_calm ? 'Hareketli izle' : 'Tekrar izle')),
        ),
    ]);
  }
}

/// Ekran okuyucu metni. Cevaptan önce yalnızca durumu, sonra doğru davranışı da anlatır.
String _describe(RoadScene s, bool answered) {
  if (s is Film) return answered ? 'Animasyon. ${s.about} Doğru davranış: ${s.after}' : 'Animasyon. ${s.about}';
  const from = {Arm.south: 'güneyden', Arm.east: 'doğudan', Arm.north: 'kuzeyden', Arm.west: 'batıdan'};
  const at = {Arm.south: 'güneyde', Arm.east: 'doğuda', Arm.north: 'kuzeyde', Arm.west: 'batıda'};
  const go = {
    Turn.straight: 'düz gidecek',
    Turn.left: 'sola dönecek',
    Turn.right: 'sağa dönecek',
    Turn.back: 'geri dönecek',
  };
  const sign = {
    ArmSign.yield: 'yol ver levhası',
    ArmSign.stop: 'dur levhası',
    ArmSign.priority: 'ana yol levhası',
    ArmSign.red: 'kırmızı ışık',
    ArmSign.green: 'yeşil ışık',
  };
  final b = StringBuffer(s.roundabout
      ? 'Dönel kavşak çizimi.'
      : s.closed.isEmpty
          ? 'Kavşak çizimi.'
          : 'T kavşak çizimi.');
  if (s.rails) b.write(' Doğu batı yolunda tramvay hattı var.');
  if (s.median) b.write(' Doğu batı yolu bölünmüş yoldur.');
  if (s.crosswalk) b.write(' Güney kolundaki yaya geçidinden bir yaya geçiyor.');
  // Çizimdeki araçlar geçiş sırasıyla kayıtlıdır; cevaptan önce sırayı söylememek için yöne göre okunur.
  final actors = answered ? s.actors : ([...s.actors]..sort((a, b) => a.from.index.compareTo(b.from.index)));
  for (final a in actors) {
    if (a.inside) {
      b.write(' ${a.name}: kavşağın içinde.');
    } else {
      b.write(' ${a.name}: ${from[a.from]} geliyor, ${go[a.turn]}');
      if (!a.siren) b.write(', sireni ve tepe lambası kapalı');
      b.write('.');
    }
  }
  for (final e in s.signs.entries) {
    if (sign[e.value] != null) b.write(' ${at[e.key]} ${sign[e.value]}.');
  }
  if (answered && s.actors.length > 1) {
    final order = [
      for (var i = 0; i < s.actors.length; i++)
        if (!s.waits.contains(i)) s.actors[i].name
    ];
    b.write(' Geçiş sırası: ${order.join(', ')}.');
  }
  return b.toString();
}

void _center(Canvas c, Size size) {
  c.scale(size.width / sceneW, size.height / sceneH);
  c.translate(sceneW / 2, sceneH / 2);
}

/// Hareket etmeyen zemin; animasyon sırasında yeniden çizilmez.
class _StagePainter extends CustomPainter {
  const _StagePainter(this.scene);
  final RoadScene scene;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _center(canvas, size);
    final s = scene;
    if (s is Film) {
      drawStage(canvas, s.stage);
    } else {
      drawCrossing(canvas, s);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StagePainter o) => o.scene != scene;
}

class _MotionPainter extends CustomPainter {
  _MotionPainter(this.scene, this.tracks, this.paths, this.ac, this.play) : super(repaint: ac);
  final RoadScene scene;
  final List<Track> tracks;
  final List<PathMetric> paths;
  final AnimationController ac;
  final bool play;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    _center(canvas, size);
    final s = scene;
    final moving = ac.isAnimating;
    if (s is Film) {
      drawFilm(canvas, s, tracks, ac.value * (s.intro + s.length) - s.intro, moving);
    } else {
      // Gösteri bitince araçlar başlangıç yerlerinde sıra numaralarıyla görünür.
      final done = play && !moving;
      drawActors(canvas, s, paths, done ? 0 : ac.value, moving, done);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MotionPainter o) => o.play != play || o.scene != scene;
}
