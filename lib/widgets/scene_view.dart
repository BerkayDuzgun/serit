import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/scenes.dart';

/// Kavşak sahnesi. Cevaptan önce durağandır; [play] true olunca araçlar doğru sırayla geçer.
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

  int get steps => scene.actors.length - scene.waits.length + (scene.crosswalk ? 1 : 0);

  @override
  void initState() {
    super.initState();
    ac = AnimationController(vsync: this, duration: Duration(milliseconds: 1700 * steps));
  }

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.play && !_started) _run();
  }

  @override
  void didUpdateWidget(SceneView old) {
    super.didUpdateWidget(old);
    if (widget.play && !old.play) _run();
  }

  void _run() {
    _started = true;
    // Hareketi azalt ayarı açıksa sahne durağan kalır, sıra numaraları gösterilir.
    if (MediaQuery.disableAnimationsOf(context)) return;
    ac.forward(from: 0);
  }

  @override
  void dispose() {
    ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final names = scene.actors.map((a) => a.name).join(', ');
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Semantics(
        label: 'Kavşak çizimi. Araçlar: $names',
        image: true,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 1.35,
            child: AnimatedBuilder(
              animation: ac,
              builder: (_, _) => CustomPaint(
                painter: _ScenePainter(scene, ac.value, widget.play && !ac.isAnimating),
                size: Size.infinite,
              ),
            ),
          ),
        ),
      ),
      if (widget.play)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
              onPressed: () => ac.forward(from: 0),
              icon: const Icon(Icons.replay, size: 18),
              label: const Text('Tekrar izle')),
        ),
    ]);
  }
}

/// Sahne 270x200 birimlik bir düzlemde çizilir; merkez kavşağın ortasıdır.
class _ScenePainter extends CustomPainter {
  _ScenePainter(this.s, this.t, this.showOrder);
  final RoadScene s;
  final double t;
  final bool showOrder;

  static const hw = 26.0; // yarım yol genişliği
  static const lane = 13.0;
  static const angles = {Arm.south: 0.0, Arm.east: -pi / 2, Arm.north: pi, Arm.west: pi / 2};

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 270, size.height / 200);
    canvas.translate(135, 100);
    _ground(canvas);
    for (final e in s.signs.entries) {
      _sign(canvas, e.key, e.value);
    }
    final steps = s.actors.length - s.waits.length + (s.crosswalk ? 1 : 0);
    var step = 0;
    double seg(int i) => ((t * steps) - i).clamp(0.0, 1.0);
    if (s.crosswalk) {
      _pedestrian(canvas, Curves.linear.transform(seg(0)));
      step = 1;
    }
    for (var i = 0; i < s.actors.length; i++) {
      final a = s.actors[i];
      final waits = s.waits.contains(i);
      final p = waits ? 0.0 : Curves.easeIn.transform(seg(step));
      if (!waits) step++;
      _actor(canvas, a, p);
      if (showOrder && !waits && !s.crosswalk) _order(canvas, a, i + 1);
    }
    canvas.restore();
  }

  void _ground(Canvas c) {
    c.drawRect(const Rect.fromLTWH(-135, -100, 270, 200), Paint()..color = const Color(0xFF7FA76A));
    final block = Paint()..color = const Color(0xFF92B87D);
    for (final sx in [-1, 1]) {
      for (final sy in [-1, 1]) {
        c.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset(sx * 92.0, sy * 74.0), width: 92, height: 60), const Radius.circular(10)),
            block);
      }
    }
    final curb = Paint()..color = const Color(0xFFD5D8DC);
    final road = Paint()..color = const Color(0xFF3B434E);
    for (final p in [(curb, hw + 3), (road, hw)]) {
      c.drawRect(Rect.fromLTRB(-p.$2, -100, p.$2, 100), p.$1);
      c.drawRect(Rect.fromLTRB(-135, -p.$2, 135, p.$2), p.$1);
    }
    c.drawRect(const Rect.fromLTRB(-hw, -hw - 4, hw, hw + 4), road);
    c.drawRect(const Rect.fromLTRB(-hw - 4, -hw, hw + 4, hw), road);
    if (s.roundabout) {
      c.drawCircle(Offset.zero, 53, curb);
      c.drawCircle(Offset.zero, 50, road);
      c.drawCircle(Offset.zero, 20, curb);
      c.drawCircle(Offset.zero, 17, Paint()..color = const Color(0xFF7FA76A));
    }
    final start = s.roundabout ? 56.0 : hw + 8;
    final line = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.6;
    for (final a in Arm.values) {
      c.save();
      c.rotate(angles[a]!);
      final len = a == Arm.south || a == Arm.north ? 100.0 : 135.0;
      for (var y = start + 4; y < len; y += 12) {
        c.drawLine(Offset(0, y), Offset(0, y + 6), line);
      }
      if (!s.roundabout && !(s.crosswalk && a == Arm.south) && s.signs[a] != ArmSign.priority) {
        c.drawLine(Offset(2, start), Offset(hw - 2, start), line..strokeWidth = 2.6);
        line.strokeWidth = 1.6;
      }
      c.restore();
    }
    if (s.crosswalk) {
      final w = Paint()..color = Colors.white;
      for (var x = -hw + 3; x < hw - 2; x += 8) {
        c.drawRect(Rect.fromLTWH(x, hw + 8, 4.5, 14), w);
      }
    }
    if (s.rails) {
      final r = Paint()
        ..color = const Color(0xFFB9C0C9)
        ..strokeWidth = 1.4;
      for (final y in [lane - 4.5, lane + 4.5]) {
        c.drawLine(Offset(-135, y), Offset(135, y), r);
      }
    }
  }

  /// Aracın yolu; yerel eksende araç güneyden (+y) gelir ve kuzeye (-y) gider.
  Path _path(Actor a) {
    final p = Path()..moveTo(lane, 58);
    if (s.roundabout) {
      if (a.from == Arm.west) {
        // Kırmızı araç zaten kavşağın içindedir.
        final q = Path()..addArc(Rect.fromCircle(center: Offset.zero, radius: 34), pi * .28, -pi * .62);
        q.quadraticBezierTo(8, -48, lane, -62);
        q.lineTo(lane, -170);
        return q;
      }
      p.reset();
      p.moveTo(lane, 72);
      p.quadraticBezierTo(lane + 2, 46, 27, 22);
      p.arcTo(Rect.fromCircle(center: Offset.zero, radius: 34), pi * .22, -pi * .5, false);
      p.quadraticBezierTo(10, -46, lane, -62);
      p.lineTo(lane, -170);
      return p;
    }
    switch (a.turn) {
      case Turn.straight:
        p.lineTo(lane, -190);
      case Turn.left:
        p.lineTo(lane, 12);
        p.quadraticBezierTo(lane, -lane, -14, -lane);
        p.lineTo(-190, -lane);
      case Turn.right:
        p.lineTo(lane, 28);
        p.quadraticBezierTo(lane, lane, 28, lane);
        p.lineTo(190, lane);
    }
    return p;
  }

  void _actor(Canvas c, Actor a, double p) {
    c.save();
    // Dönel kavşaktaki kırmızı araç için yol, dünya ekseninde tanımlıdır.
    if (!(s.roundabout && a.from == Arm.west)) c.rotate(angles[a.from]!);
    final m = _path(a).computeMetrics().first;
    final tan = m.getTangentForOffset(m.length * p)!;
    c.translate(tan.position.dx, tan.position.dy);
    c.rotate(atan2(tan.vector.dy, tan.vector.dx) + pi / 2);
    _vehicle(c, a, p);
    c.restore();
  }

  void _vehicle(Canvas c, Actor a, double p) {
    final body = Paint()..color = Color(a.color);
    final glass = Paint()..color = const Color(0xFF1A2430);
    final shadow = Paint()..color = const Color(0x44000000);
    RRect rr(double w, double h, [double r = 4]) =>
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: w, height: h), Radius.circular(r));
    if (a.kind == Kind.bicycle) {
      final l = Paint()
        ..color = const Color(0xFF10161D)
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round;
      c.drawLine(const Offset(0, -11), const Offset(0, 11), l);
      c.drawLine(const Offset(-5, -5), const Offset(5, -5), l);
      c.drawOval(Rect.fromCenter(center: const Offset(0, 1), width: 10, height: 7), body);
      c.drawCircle(const Offset(0, -1), 3.4, Paint()..color = const Color(0xFFF2C9A1));
      return;
    }
    final (w, h) = switch (a.kind) {
      Kind.tram => (15.0, 50.0),
      Kind.fire => (16.0, 36.0),
      Kind.ambulance => (15.0, 31.0),
      _ => (14.0, 27.0),
    };
    // Uzun araçlar kavşağa taşmasın diye arkaya kaydırılır.
    c.translate(0, (h - 27) / 2);
    c.drawRRect(rr(w, h).shift(const Offset(1.5, 1.5)), shadow);
    c.drawRRect(rr(w, h), body);
    final front = -h / 2;
    c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(-w / 2 + 2, front + 6, w - 4, 5), const Radius.circular(1.5)), glass);
    final lamp = Paint()..color = const Color(0xFFFFF3B0);
    c.drawCircle(Offset(-w / 2 + 3, front + 1.5), 1.4, lamp);
    c.drawCircle(Offset(w / 2 - 3, front + 1.5), 1.4, lamp);
    switch (a.kind) {
      case Kind.car:
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-w / 2 + 2, h / 2 - 6, w - 4, 3.5), const Radius.circular(1.5)), glass);
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-w / 2 + 2.5, front + 12, w - 5, h - 20), const Radius.circular(2)),
            Paint()..color = const Color(0x26FFFFFF));
      case Kind.tram:
        for (var y = front + 15; y < h / 2 - 6; y += 9) {
          c.drawRect(Rect.fromLTWH(-w / 2 + 3, y, w - 6, 5), glass..color = const Color(0xFF5A4A1C));
        }
      case Kind.ambulance || Kind.fire:
        final on = ((p * 14).floor()).isEven;
        c.drawRect(Rect.fromLTWH(-5, front + 13, 5, 2.6), Paint()..color = on ? const Color(0xFFFF3B30) : const Color(0xFF1F6FE0));
        c.drawRect(Rect.fromLTWH(0, front + 13, 5, 2.6), Paint()..color = on ? const Color(0xFF1F6FE0) : const Color(0xFFFF3B30));
        if (a.kind == Kind.ambulance) {
          final r = Paint()..color = const Color(0xFFD8352B);
          c.drawRect(Rect.fromCenter(center: const Offset(0, 7), width: 9, height: 3), r);
          c.drawRect(Rect.fromCenter(center: const Offset(0, 7), width: 3, height: 9), r);
        } else {
          final l = Paint()
            ..color = const Color(0xFFE8ECF1)
            ..strokeWidth = 1.3;
          c.drawLine(Offset(-3, front + 18), Offset(-3, h / 2 - 3), l);
          c.drawLine(Offset(3, front + 18), Offset(3, h / 2 - 3), l);
          for (var y = front + 20; y < h / 2 - 3; y += 4) {
            c.drawLine(Offset(-3, y), Offset(3, y), l);
          }
        }
      case Kind.bicycle:
        break;
    }
    if (a.turn != Turn.straight) {
      final x = a.turn == Turn.left ? -w / 2 : w / 2;
      final o = Paint()..color = const Color(0xFFFF9F0A);
      c.drawCircle(Offset(x, front + 3), 2.6, o);
      c.drawCircle(Offset(x, h / 2 - 3), 2.6, o);
      // Niyet oku: animasyondan önce de dönüş yönü anlaşılsın.
      final d = a.turn == Turn.left ? -1.0 : 1.0;
      final l = Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      final y = front - 7;
      c.drawPath(
          Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(0, y - 8, d * 9, y - 8)
            ..moveTo(d * 5.5, y - 11.5)
            ..lineTo(d * 9.5, y - 8)
            ..lineTo(d * 5.5, y - 4.5),
          l);
    }
  }

  void _pedestrian(Canvas c, double p) {
    final x = -hw - 9 + p * (hw * 2 + 20);
    c.save();
    c.translate(x, hw + 15);
    c.drawOval(Rect.fromCenter(center: Offset.zero, width: 7, height: 12), Paint()..color = const Color(0xFFB5432E));
    c.drawCircle(Offset.zero, 3.6, Paint()..color = const Color(0xFF3A2A20));
    c.restore();
  }

  Offset _world(Arm a, Offset o) {
    final r = angles[a]!;
    return Offset(o.dx * cos(r) - o.dy * sin(r), o.dx * sin(r) + o.dy * cos(r));
  }

  void _sign(Canvas c, Arm a, ArmSign sign) {
    if (sign == ArmSign.none) return;
    final pos = _world(a, const Offset(hw + 15, 46));
    c.save();
    c.translate(pos.dx, pos.dy);
    final white = Paint()..color = Colors.white;
    final red = Paint()..color = const Color(0xFFCE1126);
    Path poly(int n, double r, double rot) {
      final p = Path();
      for (var i = 0; i < n; i++) {
        final o = Offset(r * cos(rot + i * 2 * pi / n), r * sin(rot + i * 2 * pi / n));
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      return p..close();
    }

    switch (sign) {
      case ArmSign.yield:
        c.drawPath(poly(3, 13, pi / 2), red);
        c.drawPath(poly(3, 7.5, pi / 2), white);
      case ArmSign.stop:
        c.drawPath(poly(8, 12, pi / 8), white);
        c.drawPath(poly(8, 11, pi / 8), red);
        _text(c, 'DUR', 7.5, Colors.white, Offset.zero);
      case ArmSign.priority:
        c.drawPath(poly(4, 13, 0), white);
        c.drawPath(poly(4, 9, 0), Paint()..color = Yellow.sign);
      case ArmSign.red || ArmSign.green:
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 13, height: 32), const Radius.circular(4)),
            Paint()..color = const Color(0xFF14191F));
        final on = sign == ArmSign.red ? 0 : 2;
        const cols = [Color(0xFFFF3B30), Color(0xFFFFC21F), Color(0xFF34D065)];
        for (var i = 0; i < 3; i++) {
          c.drawCircle(Offset(0, (i - 1) * 9.5), 3.8, Paint()..color = i == on ? cols[i] : const Color(0xFF39424E));
        }
      case ArmSign.none:
        break;
    }
    c.restore();
  }

  void _order(Canvas c, Actor a, int n) {
    final o = s.roundabout && a.from == Arm.west ? const Offset(0, 0) : _world(a.from, const Offset(-lane, 58));
    c.drawCircle(o, 9.5, Paint()..color = Colors.white);
    c.drawCircle(o, 8, Paint()..color = const Color(0xFF14191F));
    _text(c, '$n', 11, Colors.white, o);
  }

  void _text(Canvas c, String s, double size, Color color, Offset at) {
    final tp = TextPainter(
        text: TextSpan(text: s, style: TextStyle(fontFamily: 'Barlow', fontSize: size, color: color, fontWeight: FontWeight.w700)),
        textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(c, at - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_ScenePainter o) => o.t != t || o.showOrder != showOrder || o.s != s;
}

class Yellow {
  static const sign = Color(0xFFFFC21F);
}
