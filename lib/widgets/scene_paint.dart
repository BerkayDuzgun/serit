import 'dart:math';
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

import '../data/scenes.dart';

/// Sahnelerin çizim araçları. Düzlem 270 x 200 birimdir; (0, 0) ortadır.
const sceneW = 270.0, sceneH = 200.0;

const _hw = 26.0; // kavşak kollarının yarım genişliği
const _lane = 13.0;

const _grass = Color(0xFF7FA76A);
const _grassLight = Color(0xFF92B87D);
const _asphalt = Color(0xFF3B434E);
const _curb = Color(0xFFD5D8DC);
const _ink = Color(0xFF14191F);
const _amber = Color(0xFFFF9F0A);
const _signRed = Color(0xFFCE1126);
const _shade = Color(0x33000000);
const _pole = Color(0xFF7A838E);

double _armAngle(Arm a) {
  switch (a) {
    case Arm.south:
      return 0;
    case Arm.east:
      return -pi / 2;
    case Arm.north:
      return pi;
    case Arm.west:
      return pi / 2;
  }
}

/// Kavşağın yerel eksenindeki (araç güneyden gelir) noktanın düzlemdeki yeri.
Offset armPoint(Arm a, double x, double y) {
  final r = _armAngle(a);
  return Offset(x * cos(r) - y * sin(r), x * sin(r) + y * cos(r));
}

// --- Hareket ---

/// Değerler arasında taşma yapmadan yumuşak geçiş (monoton Hermite eğrisi).
double glide(List<At> k, double t) {
  if (k.isEmpty) return 0;
  if (t <= k.first.t) return k.first.v;
  if (t >= k.last.t) return k.last.v;
  var i = 0;
  while (k[i + 1].t < t) {
    i++;
  }
  double rate(int j) => (k[j + 1].v - k[j].v) / (k[j + 1].t - k[j].t);
  double slope(int j) {
    if (j == 0) return rate(0);
    if (j == k.length - 1) return rate(j - 1);
    final a = rate(j - 1);
    final b = rate(j);
    if (a * b <= 0) return 0;
    return 2 * a * b / (a + b);
  }

  final h = k[i + 1].t - k[i].t;
  final u = (t - k[i].t) / h;
  final u2 = u * u;
  final u3 = u2 * u;
  return (2 * u3 - 3 * u2 + 1) * k[i].v +
      (u3 - 2 * u2 + u) * h * slope(i) +
      (3 * u2 - 2 * u3) * k[i + 1].v +
      (u3 - u2) * h * slope(i + 1);
}

/// [t] anına kadar verilmiş son değer.
double lastValue(List<At> k, double t) {
  var v = 0.0;
  for (final a in k) {
    if (a.t <= t) v = a.v;
  }
  return v;
}

/// Aracın kavşaktaki yolu; güneyden gelir. İlk 100 birim bekleme noktasına yaklaşmadır.
Path _crossPath(Turn turn, bool ring) {
  final p = Path();
  if (ring) {
    p.moveTo(_lane, 172);
    p.lineTo(_lane, 72);
    if (turn == Turn.right) {
      p.cubicTo(15, 40, 40, 15, 62, _lane);
      p.lineTo(200, _lane);
      return p;
    }
    p.quadraticBezierTo(15, 46, 34 * cos(pi * .22), 34 * sin(pi * .22));
    final circle = Rect.fromCircle(center: Offset.zero, radius: 34);
    switch (turn) {
      case Turn.left:
        p.arcTo(circle, pi * .22, -pi, false);
        p.quadraticBezierTo(-46, -10, -62, -_lane);
        p.lineTo(-200, -_lane);
      case Turn.back:
        p.arcTo(circle, pi * .22, -pi * 1.5, false);
        p.quadraticBezierTo(-10, 46, -_lane, 62);
        p.lineTo(-_lane, 200);
      default:
        p.arcTo(circle, pi * .22, -pi * .5, false);
        p.quadraticBezierTo(10, -46, _lane, -62);
        p.lineTo(_lane, -200);
    }
    return p;
  }
  p.moveTo(_lane, 158);
  switch (turn) {
    case Turn.straight:
      p.lineTo(_lane, -190);
    case Turn.left:
      p.lineTo(_lane, 12);
      p.quadraticBezierTo(_lane, -_lane, -14, -_lane);
      p.lineTo(-190, -_lane);
    case Turn.right:
      p.lineTo(_lane, 30);
      p.quadraticBezierTo(_lane, _lane, 30, _lane);
      p.lineTo(190, _lane);
    case Turn.back:
      p.lineTo(_lane, 6);
      p.cubicTo(_lane, -17, -_lane, -17, -_lane, 6);
      p.lineTo(-_lane, 190);
  }
  return p;
}

/// Dönel kavşağın içinde, batıdan güney girişinin önünden geçip kuzeye çıkan araç.
Path _insidePath() {
  final p = Path();
  p.addArc(Rect.fromCircle(center: Offset.zero, radius: 34), pi * .8, -pi * 1.12);
  p.quadraticBezierTo(8, -48, _lane, -62);
  p.lineTo(_lane, -190);
  return p;
}

/// Konum, yön (radyan, 0 yukarı) ve hız.
class Pose {
  const Pose(this.x, this.y, this.a, this.v);
  final double x, y, a, v;
}

/// Bir oyuncunun zaman çizelgesi. Yol ölçümü bir kez yapılır.
class Track {
  Track(this.mover) {
    final m = mover;
    if (m is Trip) {
      _metric = _crossPath(m.turn, m.ring).computeMetrics().first;
      _turn = _armAngle(m.from);
    } else {
      _xs = [for (final p in m.way) At(p.t, p.x)];
      _ys = [for (final p in m.way) At(p.t, p.y)];
    }
  }

  final Mover mover;
  PathMetric? _metric;
  double _turn = 0;
  List<At> _xs = const [];
  List<At> _ys = const [];

  bool get parked => _metric == null && _xs.length < 2;

  Offset _at(double t) {
    final m = mover;
    final metric = _metric;
    if (m is Trip && metric != null) {
      final d = (100 + glide(m.trip, t)).clamp(0.0, metric.length);
      final o = metric.getTangentForOffset(d)!.position;
      return Offset(o.dx * cos(_turn) - o.dy * sin(_turn), o.dx * sin(_turn) + o.dy * cos(_turn));
    }
    return Offset(glide(_xs, t), glide(_ys, t));
  }

  double _speed(double t) => (_at(t + .05) - _at(t - .05)).distance / .1;

  double _heading(double t) {
    final m = mover;
    if (m.aim.isNotEmpty) return glide(m.aim, t) * pi / 180;
    final metric = _metric;
    if (m is Trip && metric != null) {
      final d = (100 + glide(m.trip, t)).clamp(0.0, metric.length);
      final v = metric.getTangentForOffset(d)!.vector;
      return atan2(v.dy, v.dx) + pi / 2 + _turn;
    }
    // Araç dururken en son gittiği, hiç gitmediyse gideceği yöne bakar.
    for (var s = .06; s < 12; s *= 1.5) {
      final d = _at(t + .02) - _at(t - s);
      if (d.distance > .4) return atan2(d.dy, d.dx) + pi / 2;
    }
    for (var s = .06; s < 12; s *= 1.5) {
      final d = _at(t + s) - _at(t);
      if (d.distance > .4) return atan2(d.dy, d.dx) + pi / 2;
    }
    return m.face * pi / 180;
  }

  Pose pose(double t) {
    final o = _at(t);
    return Pose(o.dx, o.dy, _heading(t), parked ? 0 : _speed(t));
  }

  bool braking(double t) {
    if (parked) return false;
    final v = _speed(t);
    return v < 1 || v < _speed(t - .25) * .92 - 1;
  }
}

// --- Yazı ---

final _texts = <String, TextPainter>{};

TextPainter _text(String s, double size, Color color) => _texts.putIfAbsent(
    '$s|$size|${color.toARGB32()}',
    () => TextPainter(
        text: TextSpan(
            text: s, style: TextStyle(fontFamily: 'Barlow', fontSize: size, color: color, fontWeight: FontWeight.w700)),
        textDirection: TextDirection.ltr)
      ..layout());

void drawText(Canvas c, String s, double size, Color color, Offset at) {
  final tp = _text(s, size, color);
  tp.paint(c, Offset(at.dx - tp.width / 2, at.dy - tp.height / 2));
}

// --- Zemin ---

Paint _fill(Color color) => Paint()..color = color;

Paint _stroke(Color color, double w) => Paint()
  ..color = color
  ..strokeWidth = w
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.butt;

RRect _rr(double x, double y, double w, double h, double r) =>
    RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: w, height: h), Radius.circular(r));

Path _curve(List<double> p) {
  final path = Path()..moveTo(p[0], p[1]);
  if (p.length == 4) {
    path.lineTo(p[2], p[3]);
  } else if (p.length == 6) {
    path.quadraticBezierTo(p[2], p[3], p[4], p[5]);
  } else {
    path.cubicTo(p[2], p[3], p[4], p[5], p[6], p[7]);
  }
  return path;
}

void drawGrass(Canvas c) {
  c.drawRect(const Rect.fromLTWH(-sceneW / 2, -sceneH / 2, sceneW, sceneH), _fill(_grass));
}

void drawTree(Canvas c, double x, double y) {
  c.drawCircle(Offset(x + 2.5, y + 3), 9, _fill(_shade));
  c.drawCircle(Offset(x, y), 9, _fill(const Color(0xFF4C7F45)));
  c.drawCircle(Offset(x - 2, y - 2), 6, _fill(const Color(0xFF5F9655)));
  c.drawCircle(Offset(x - 3, y - 3.5), 2.8, _fill(const Color(0xFF7BB06C)));
}

/// Dekorun durağan kısmı. Kaldırımlar önce, asfaltlar sonra çizilir ki yollar birleşsin.
void drawStage(Canvas c, List<Piece> stage) {
  drawGrass(c);
  for (final p in stage) {
    if (p is Box && p.under) _drawBox(c, p);
  }
  for (final p in stage) {
    if (p is Road && p.curb) c.drawPath(_curve(p.pts), _stroke(_curb, p.w + 6));
  }
  for (final p in stage) {
    if (p is Road) c.drawPath(_curve(p.pts), _stroke(_asphalt, p.w));
  }
  for (final p in stage) {
    if (p is Cross) {
      drawCross(c, p);
    } else if (p is Line) {
      _drawLine(c, p);
    } else if (p is Zebra) {
      _drawZebra(c, p);
    } else if (p is Box && !p.under) {
      _drawBox(c, p);
    } else if (p is Rail) {
      _drawRail(c, p);
    } else if (p is Slope) {
      _drawSlope(c, p);
    } else if (p is Arrow) {
      _drawArrow(c, p);
    } else if (p is Prop) {
      _drawProp(c, p);
    } else if (p is Post) {
      // Levhanın kendisi SceneView içinde görsel olarak konur; burada direği ve gölgesi var.
      c.drawLine(Offset(p.x, p.y), Offset(p.x + 5, p.y + p.size * .8), _stroke(_shade, 3));
      c.drawLine(Offset(p.x, p.y), Offset(p.x, p.y + p.size * .78), _stroke(_pole, 2.2));
    }
  }
}

void _drawLine(Canvas c, Line l) {
  final paint = _stroke(Colors.white, l.w);
  final path = _curve(l.pts);
  if (!l.dash) {
    c.drawPath(path, paint);
    return;
  }
  final m = path.computeMetrics().first;
  for (var d = 2.0; d < m.length; d += 13) {
    c.drawPath(m.extractPath(d, min(d + 7, m.length)), paint);
  }
}

void _drawZebra(Canvas c, Zebra z) {
  final w = _fill(Colors.white);
  if (z.across) {
    for (var x = z.x - z.w / 2; x < z.x + z.w / 2 - 2; x += 8) {
      c.drawRect(Rect.fromLTWH(x, z.y - z.h / 2, 4.5, z.h), w);
    }
  } else {
    for (var y = z.y - z.h / 2; y < z.y + z.h / 2 - 2; y += 8) {
      c.drawRect(Rect.fromLTWH(z.x - z.w / 2, y, z.w, 4.5), w);
    }
  }
}

void _drawBox(Canvas c, Box b) {
  if (b.tall) c.drawRRect(_rr(b.x + 3, b.y + 4, b.w, b.h, b.r), _fill(_shade));
  c.drawRRect(_rr(b.x, b.y, b.w, b.h, b.r), _fill(Color(b.color)));
  if (b.tall) {
    c.drawRRect(_rr(b.x, b.y, b.w - 7, b.h - 7, b.r), _fill(const Color(0x1FFFFFFF)));
  }
  if (b.text.isNotEmpty) drawText(c, b.text, 9, Colors.white, Offset(b.x, b.y));
}

void _drawRail(Canvas c, Rail r) {
  final dx = r.x2 - r.x1;
  final dy = r.y2 - r.y1;
  final len = sqrt(dx * dx + dy * dy);
  final ux = dx / len;
  final uy = dy / len;
  c.drawLine(Offset(r.x1, r.y1), Offset(r.x2, r.y2), _stroke(const Color(0xFF9A938A), 24));
  final tie = _stroke(const Color(0xFF6B4F3A), 3);
  for (var d = 3.0; d < len; d += 9) {
    final x = r.x1 + ux * d;
    final y = r.y1 + uy * d;
    c.drawLine(Offset(x - uy * 10, y + ux * 10), Offset(x + uy * 10, y - ux * 10), tie);
  }
  final steel = _stroke(const Color(0xFFE3E7EC), 1.8);
  for (final s in const [-6.0, 6.0]) {
    c.drawLine(Offset(r.x1 - uy * s, r.y1 + ux * s), Offset(r.x2 - uy * s, r.y2 + ux * s), steel);
  }
}

void _drawSlope(Canvas c, Slope s) {
  c.save();
  c.translate(s.x, s.y);
  c.rotate(s.deg * pi / 180);
  // Yerel eksende yokuş yukarı (-y) çıkar; aşağısı koyu, yukarısı açıktır.
  for (var i = 0; i < 8; i++) {
    final h = s.h / 8;
    final y = s.h / 2 - (i + 1) * h;
    final tone = i < 4 ? Color.fromARGB((4 - i) * 13, 0, 0, 0) : Color.fromARGB((i - 3) * 11, 255, 255, 255);
    c.drawRect(Rect.fromLTWH(-s.w / 2, y, s.w, h), _fill(tone));
  }
  // Yokuş yukarıyı gösteren oklar
  for (final k in const [-.3, 0.0, .3]) {
    final y = s.h * k;
    c.drawPath(
        Path()
          ..moveTo(-6, y + 4)
          ..lineTo(0, y - 3)
          ..lineTo(6, y + 4),
        _stroke(const Color(0x8CFFFFFF), 2.2));
  }
  c.restore();
}

void _drawArrow(Canvas c, Arrow a) {
  c.save();
  c.translate(a.x, a.y);
  c.rotate(a.deg * pi / 180);
  final p = Path()
    ..moveTo(-1.2, 9)
    ..lineTo(1.2, 9)
    ..lineTo(1.2, -2)
    ..lineTo(4, -2)
    ..lineTo(0, -10)
    ..lineTo(-4, -2)
    ..lineTo(-1.2, -2)
    ..close();
  c.drawPath(p, _fill(const Color(0xCCFFFFFF)));
  c.restore();
}

void _drawProp(Canvas c, Prop p) {
  switch (p.thing) {
    case Thing.tree:
      drawTree(c, p.x, p.y);
    case Thing.cone:
      c.drawCircle(Offset(p.x + 1, p.y + 1.5), 4.6, _fill(_shade));
      c.drawRRect(_rr(p.x, p.y, 8.5, 8.5, 1.5), _fill(const Color(0xFFD9541E)));
      c.drawCircle(Offset(p.x, p.y), 3, _fill(Colors.white));
      c.drawCircle(Offset(p.x, p.y), 1.6, _fill(const Color(0xFFD9541E)));
    case Thing.hydrant:
      c.drawCircle(Offset(p.x + 1.5, p.y + 2), 5.5, _fill(_shade));
      c.drawRRect(_rr(p.x, p.y, 14, 4, 2), _fill(const Color(0xFFA81E14)));
      c.drawCircle(Offset(p.x, p.y), 5, _fill(const Color(0xFFD8352B)));
      c.drawCircle(Offset(p.x, p.y), 2, _fill(const Color(0xFFFFC21F)));
    case Thing.pole:
      c.drawLine(Offset(p.x, p.y), Offset(p.x + 9, p.y + 7), _stroke(_shade, 3));
      c.drawCircle(Offset(p.x, p.y), 4, _fill(const Color(0xFF5A636E)));
      c.drawCircle(Offset(p.x, p.y), 2, _fill(const Color(0xFFD5D8DC)));
  }
}

/// Kavşak zemini: köşe parselleri, kollar, çizgiler, yaya geçitleri.
void drawCross(Canvas c, Cross s) {
  final block = _fill(_grassLight);
  for (final sx in const [-1.0, 1.0]) {
    for (final sy in const [-1.0, 1.0]) {
      c.drawRRect(_rr(sx * 92, sy * 74, 92, 60, 10), block);
    }
  }
  drawTree(c, -112, -84);
  drawTree(c, -92, -72);
  drawTree(c, 110, 82);
  drawTree(c, 116, -86);

  double reach(Arm a) => s.closed.contains(a) ? 0 : (a == Arm.south || a == Arm.north ? sceneH / 2 : sceneW / 2);
  for (var pass = 0; pass < 2; pass++) {
    final paint = _fill(pass == 0 ? _curb : _asphalt);
    final w = pass == 0 ? _hw + 3 : _hw;
    c.drawRect(Rect.fromLTRB(-w, -max(reach(Arm.north), w), w, max(reach(Arm.south), w)), paint);
    c.drawRect(Rect.fromLTRB(-max(reach(Arm.west), w), -w, max(reach(Arm.east), w), w), paint);
    if (s.ring) c.drawCircle(Offset.zero, pass == 0 ? 53 : 50, paint);
  }
  if (s.ring) {
    c.drawCircle(Offset.zero, 20, _fill(_curb));
    c.drawCircle(Offset.zero, 17, _fill(_grass));
    drawTree(c, 0, 0);
  } else {
    // Köşeleri yuvarlat: dönen araç kaldırıma değmesin.
    for (final sx in const [-1.0, 1.0]) {
      for (final sy in const [-1.0, 1.0]) {
        if (s.closed.contains(sy > 0 ? Arm.south : Arm.north)) continue;
        if (s.closed.contains(sx > 0 ? Arm.east : Arm.west)) continue;
        final corner = Path()
          ..moveTo(sx * _hw, sy * (_hw + 8))
          ..quadraticBezierTo(sx * _hw, sy * _hw, sx * (_hw + 8), sy * _hw)
          ..lineTo(sx * (_hw - 1), sy * (_hw - 1))
          ..close();
        c.drawPath(corner, _fill(_asphalt));
      }
    }
  }

  final start = s.ring ? 56.0 : _hw + 8;
  final dash = _stroke(Colors.white, 1.6);
  final stop = _stroke(Colors.white, 2.6);
  for (final a in Arm.values) {
    if (s.closed.contains(a)) continue;
    c.save();
    c.rotate(_armAngle(a));
    final len = a == Arm.south || a == Arm.north ? sceneH / 2 : sceneW / 2;
    final zebra = s.zebras.contains(a);
    if (s.median && (a == Arm.east || a == Arm.west)) {
      c.drawRRect(_rr(0, start + 60, 8, 120, 4), _fill(_curb));
      c.drawRRect(_rr(0, start + 60, 5, 116, 2.5), _fill(_grass));
    } else {
      for (var y = start + (zebra ? 20 : 4); y < len; y += 12) {
        c.drawLine(Offset(0, y), Offset(0, y + 6), dash);
      }
    }
    if (zebra) {
      _drawZebra(c, Zebra(0, start + 7, w: 48, h: 14, across: true));
    } else if (!s.ring && s.stops.contains(a)) {
      c.drawLine(Offset(s.median && (a == Arm.east || a == Arm.west) ? 5 : 2, start), Offset(_hw - 2, start), stop);
    }
    c.restore();
  }
  if (s.rails) {
    final r = _stroke(const Color(0xFFB9C0C9), 1.4);
    for (final y in const [_lane - 4.5, _lane + 4.5]) {
      c.drawLine(Offset(-sceneW / 2, y), Offset(sceneW / 2, y), r);
    }
  }
}

// --- Araçlar ve yayalar ---

/// Aracın o andaki görünümü.
class Look {
  const Look({
    this.left = false,
    this.right = false,
    this.brake = false,
    this.flash = -1,
    this.stopLamp = false,
    this.walk = 0,
    this.heading = 0,
  });

  /// Yanan sinyal lambaları.
  final bool left, right;
  final bool brake;

  /// Tepe lambasının evresi: 0 ya da 1; -1 ise kapalı.
  final int flash;
  final bool stopLamp;

  /// Yürüyüş evresi (radyan).
  final double walk;

  /// Üstündeki harfin düz durması için aracın yönü.
  final double heading;
}

Size bodySize(Kind k) => switch (k) {
      Kind.tram => const Size(15, 50),
      Kind.train => const Size(19, 130),
      Kind.fire => const Size(16, 36),
      Kind.ambulance => const Size(15, 31),
      Kind.van => const Size(15, 31),
      Kind.truck || Kind.tanker => const Size(17, 44),
      Kind.bus || Kind.schoolBus => const Size(17, 46),
      Kind.tractor => const Size(15, 24),
      _ => const Size(14, 27),
    };

/// Aracı (0, 0) noktasına, yukarı bakacak biçimde çizer. Ön tampon her türde y = -13.5 olur.
void drawVehicle(Canvas c, Kind kind, int color, String name, Look look) {
  switch (kind) {
    case Kind.person || Kind.child || Kind.blind:
      _drawPerson(c, kind, color, look.walk);
      return;
    case Kind.bicycle || Kind.motorcycle:
      _drawBike(c, kind, color, look);
      return;
    default:
      break;
  }
  final size = bodySize(kind);
  final w = size.width;
  final h = size.height;
  final body = _fill(Color(color));
  final glass = _fill(const Color(0xFF1A2430));
  c.save();
  // Uzun araçlar kavşağa taşmasın diye arkaya kaydırılır.
  c.translate(0, (h - 27) / 2);
  final front = -h / 2;
  final tail = h / 2;
  c.drawRRect(_rr(2, 2.5, w + 1, h + 1, 5), _fill(const Color(0x22000000)));
  c.drawRRect(_rr(1.2, 1.5, w, h, 4), _fill(const Color(0x44000000)));

  if (kind == Kind.tractor) {
    for (final s in const [-1.0, 1.0]) {
      c.drawRRect(_rr(s * 7.5, 5, 5, 13, 2), _fill(_ink));
      c.drawRRect(_rr(s * 5, front + 4, 3, 7, 1.5), _fill(_ink));
    }
    c.drawRRect(_rr(0, front + 7, 7, 14, 2), body);
    c.drawRRect(_rr(0, 5, 10.5, 11, 2), body);
    c.drawRRect(_rr(0, 5, 7.5, 7.5, 1.5), glass);
    _drawLamps(c, 10, front + 1, 10.5, look);
    c.restore();
    return;
  }

  final long = kind != Kind.car && kind != Kind.police;
  // Aynalar
  if (kind != Kind.train && kind != Kind.tram) {
    c.drawRRect(_rr(-w / 2 - .8, front + 9, 2.6, 2, 1), body);
    c.drawRRect(_rr(w / 2 + .8, front + 9, 2.6, 2, 1), body);
  }
  if (kind == Kind.truck || kind == Kind.tanker) {
    // Kabin ve kasa ayrı durur.
    c.drawRRect(_rr(0, front + 6, w - 1, 12, 3), body);
    c.drawRRect(_rr(0, front + 5.5, w - 4, 4, 1.5), glass);
    if (kind == Kind.tanker) {
      c.drawRRect(_rr(0, front + 28.5, w, 31, 8), _fill(const Color(0xFFDDE2E8)));
      c.drawRRect(_rr(-2.5, front + 28.5, 3, 26, 1.5), _fill(const Color(0x88FFFFFF)));
      c.drawRRect(_rr(0, front + 30, 11, 6, 1), _fill(const Color(0xFFE07B1F)));
    } else {
      c.drawRRect(_rr(0, front + 28.5, w, 31, 2), _fill(const Color(0xFFDDE2E8)));
      for (var y = front + 18; y < tail - 2; y += 6) {
        c.drawLine(Offset(-w / 2 + 2, y), Offset(w / 2 - 2, y), _stroke(const Color(0x22000000), 1));
      }
    }
  } else {
    c.drawRRect(_rr(0, 0, w, h, 4), body);
    // Ön cam, yana doğru daralan
    final cam = Path()
      ..moveTo(-w / 2 + 1.6, front + 7)
      ..quadraticBezierTo(0, front + 4.4, w / 2 - 1.6, front + 7)
      ..lineTo(w / 2 - 3, front + 11.4)
      ..lineTo(-w / 2 + 3, front + 11.4)
      ..close();
    c.drawPath(cam, glass);
  }

  switch (kind) {
    case Kind.car || Kind.police:
      c.drawRRect(_rr(0, tail - 4.6, w - 4.4, 3.4, 1.4), glass);
      c.drawRRect(_rr(-w / 2 + 1.5, 1.2, 1.4, 9, .7), glass);
      c.drawRRect(_rr(w / 2 - 1.5, 1.2, 1.4, 9, .7), glass);
      c.drawRRect(_rr(0, 1.4, w - 5.4, h - 18, 2), _fill(const Color(0x2EFFFFFF)));
    case Kind.tram || Kind.train:
      for (var y = front + 15; y < tail - 6; y += 9) {
        c.drawRect(Rect.fromLTWH(-w / 2 + 3, y, w - 6, 5), _fill(const Color(0xAA2A2F36)));
      }
      if (kind == Kind.train) {
        c.drawRect(Rect.fromLTWH(-w / 2, 0, w, 2.4), _fill(_ink));
      }
    case Kind.bus || Kind.schoolBus || Kind.van || Kind.ambulance || Kind.fire:
      c.drawRRect(_rr(0, 4.5, w - 4.5, h - 19, 2), _fill(const Color(0x24FFFFFF)));
    default:
      break;
  }
  if (kind == Kind.bus) {
    c.drawRRect(_rr(0, front + 20, 8, 6, 1.5), _fill(const Color(0x55FFFFFF)));
    c.drawRRect(_rr(0, tail - 9, 8, 6, 1.5), _fill(const Color(0x55FFFFFF)));
  }
  if (kind == Kind.schoolBus) {
    c.save();
    c.translate(0, 3);
    c.rotate(-pi / 2);
    drawText(c, 'OKUL', 8, _ink, Offset.zero);
    c.restore();
  }
  if (kind == Kind.ambulance) {
    final r = _fill(const Color(0xFFD8352B));
    c.drawRect(Rect.fromCenter(center: const Offset(0, 7), width: 9, height: 3), r);
    c.drawRect(Rect.fromCenter(center: const Offset(0, 7), width: 3, height: 9), r);
  }
  if (kind == Kind.fire) {
    final l = _stroke(const Color(0xFFE8ECF1), 1.3);
    c.drawLine(Offset(-3, front + 18), Offset(-3, tail - 3), l);
    c.drawLine(Offset(3, front + 18), Offset(3, tail - 3), l);
    for (var y = front + 20; y < tail - 3; y += 4) {
      c.drawLine(Offset(-3, y), Offset(3, y), l);
    }
  }
  if (kind == Kind.ambulance || kind == Kind.fire || kind == Kind.police) {
    _drawSiren(c, front + 14, look.flash);
  }
  _drawLamps(c, w, front + 1.5, tail - 1.5, look);
  if (kind == Kind.schoolBus && look.stopLamp) {
    c.save();
    c.translate(0, tail + 7);
    c.rotate(-look.heading);
    c.drawCircle(Offset.zero, 13, _fill(const Color(0x55FF3B30)));
    c.drawRRect(_rr(0, 0, 21, 11, 2), _fill(const Color(0xFFE0241A)));
    drawText(c, 'DUR', 9, Colors.white, Offset.zero);
    c.restore();
  }
  // Rengi ayırt edemeyenler için adın baş harfi.
  if (!long && name.isNotEmpty) {
    c.save();
    c.translate(0, 1.4);
    c.rotate(-look.heading);
    final light = Color(color).computeLuminance() > .45;
    drawText(c, name.substring(0, 1), 8.5, light || kind == Kind.police ? _ink : Colors.white, Offset.zero);
    c.restore();
  }
  c.restore();
}

/// Farlar, fren ve sinyal lambaları.
void _drawLamps(Canvas c, double w, double front, double tail, Look look) {
  final x = w / 2 - 2.6;
  for (final s in const [-1.0, 1.0]) {
    c.drawCircle(Offset(s * x, front), 1.5, _fill(const Color(0xFFFFF3B0)));
    if (look.brake) c.drawCircle(Offset(s * x, tail), 4, _fill(const Color(0x66FF2A1F)));
    c.drawRRect(_rr(s * x, tail, 3.4, 2, 1), _fill(look.brake ? const Color(0xFFFF3B30) : const Color(0xFF8E1B14)));
  }
  for (final s in const [-1.0, 1.0]) {
    if (!(s < 0 ? look.left : look.right)) continue;
    for (final y in [front + 1.5, tail - 1.5]) {
      c.drawCircle(Offset(s * w / 2, y), 5, _fill(const Color(0x55FF9F0A)));
      c.drawCircle(Offset(s * w / 2, y), 2.6, _fill(_amber));
    }
  }
}

void _drawSiren(Canvas c, double y, int flash) {
  const red = Color(0xFFFF3B30);
  const blue = Color(0xFF1F6FE0);
  if (flash < 0) {
    c.drawRect(Rect.fromLTWH(-5, y - 1.3, 10, 2.6), _fill(const Color(0xFF6B7480)));
    return;
  }
  c.drawCircle(Offset(flash == 0 ? -3.5 : 3.5, y), 7, _fill(flash == 0 ? const Color(0x55FF3B30) : const Color(0x551F6FE0)));
  c.drawRect(Rect.fromLTWH(-5, y - 1.3, 5, 2.6), _fill(flash == 0 ? red : blue));
  c.drawRect(Rect.fromLTWH(0, y - 1.3, 5, 2.6), _fill(flash == 0 ? blue : red));
}

void _drawBike(Canvas c, Kind kind, int color, Look look) {
  final motor = kind == Kind.motorcycle;
  final l = _stroke(const Color(0xFF10161D), motor ? 4 : 2.4)..strokeCap = StrokeCap.round;
  c.drawOval(Rect.fromCenter(center: const Offset(1.5, 2), width: 10, height: 22), _fill(const Color(0x33000000)));
  c.drawLine(const Offset(0, -11), const Offset(0, 11), l);
  l.strokeWidth = 2.2;
  c.drawLine(const Offset(-5.5, -5), const Offset(5.5, -5), l);
  if (motor) c.drawRRect(_rr(0, 0, 6.5, 17, 3), _fill(Color(color)));
  c.drawOval(Rect.fromCenter(center: const Offset(0, 1), width: motor ? 13 : 11, height: 8), _fill(Color(color)));
  c.drawCircle(const Offset(0, -1), 3.6, _fill(motor ? _ink : const Color(0xFFF2C9A1)));
  if (motor) c.drawRRect(_rr(0, -2.6, 4, 1.8, .9), _fill(const Color(0xFF9DB4CC)));
  if (look.brake) c.drawCircle(const Offset(0, 12), 2.2, _fill(const Color(0xFFFF3B30)));
  for (final s in const [-1.0, 1.0]) {
    if (!(s < 0 ? look.left : look.right)) continue;
    c.drawCircle(Offset(s * 6, -5), 2.6, _fill(_amber));
    c.drawCircle(Offset(s * 4, 9), 2.6, _fill(_amber));
  }
}

void _drawPerson(Canvas c, Kind kind, int color, double walk) {
  c.save();
  if (kind == Kind.child) c.scale(.85, .85);
  final step = sin(walk) * 4;
  final shoe = _fill(const Color(0xFF20262E));
  c.drawOval(Rect.fromCenter(center: const Offset(1.5, 2), width: 15, height: 9), _fill(_shade));
  c.drawOval(Rect.fromCenter(center: Offset(-2.6, -step - 1), width: 3.6, height: 6.5), shoe);
  c.drawOval(Rect.fromCenter(center: Offset(2.6, step - 1), width: 3.6, height: 6.5), shoe);
  if (kind == Kind.blind) {
    c.drawLine(const Offset(5, -2), Offset(4 + step * .8, -17), _stroke(Colors.white, 1.8));
  }
  if (kind == Kind.child) c.drawRRect(_rr(0, 4, 8, 5, 1.5), _fill(const Color(0xFF7A4FB0)));
  c.drawOval(Rect.fromCenter(center: Offset.zero, width: 14, height: 7.5), _fill(Color(color)));
  c.drawCircle(const Offset(0, -.5), 3.8, _fill(const Color(0xFF3A2A20)));
  c.drawCircle(const Offset(0, -2.2), 2.2, _fill(const Color(0xFFE9BE96)));
  c.restore();
}

/// Dönüş niyetini gösteren ok; aracın önüne çizilir.
void drawTurnHint(Canvas c, Turn turn) {
  if (turn == Turn.straight) return;
  final d = turn == Turn.right ? 1.0 : -1.0;
  final l = _stroke(Colors.white, 2)..strokeCap = StrokeCap.round;
  const y = -20.5;
  final p = Path()..moveTo(0, y);
  if (turn == Turn.back) {
    p.cubicTo(0, y - 11, -10, y - 11, -10, y);
    p.moveTo(-13.5, y - 3.5);
    p.lineTo(-10, y + .5);
    p.lineTo(-6.5, y - 3.5);
  } else {
    p.quadraticBezierTo(0, y - 8, d * 9, y - 8);
    p.moveTo(d * 5.5, y - 11.5);
    p.lineTo(d * 9.5, y - 8);
    p.lineTo(d * 5.5, y - 4.5);
  }
  c.drawPath(p, l);
}

/// Kör nokta alanları: sürücünün iki yanında, arkaya doğru açılan üçgenler.
void drawBlindSpots(Canvas c) {
  for (final s in const [-1.0, 1.0]) {
    final p = Path()
      ..moveTo(s * 7, -3)
      ..lineTo(s * 40, 14)
      ..lineTo(s * 40, 46)
      ..lineTo(s * 13, 40)
      ..close();
    c.drawPath(p, _fill(const Color(0x4DFFC21F)));
    c.drawPath(p, _stroke(const Color(0x99FFC21F), 1));
  }
}

void drawBeam(Canvas c, double level) {
  if (level < .5) return;
  final high = level > 1.5;
  final len = high ? 120.0 : 52.0;
  final spread = high ? 30.0 : 17.0;
  for (var i = 3; i > 0; i--) {
    final k = i / 3;
    final p = Path()
      ..moveTo(-5, -13)
      ..lineTo(5, -13)
      ..lineTo(5 + spread * k, -13 - len * k)
      ..lineTo(-5 - spread * k, -13 - len * k)
      ..close();
    c.drawPath(p, _fill(high ? const Color(0x33FFF6C8) : const Color(0x30FFEFA8)));
  }
}

// --- İşaretler ---

void drawLightHead(Canvas c, double x, double y, Light light, bool blinkOn, {bool rail = false}) {
  if (rail) {
    c.drawRRect(_rr(x + 1, y + 1.5, 27, 14, 5), _fill(_shade));
    c.drawRRect(_rr(x, y, 27, 14, 5), _fill(_ink));
    final active = light == Light.flashRed || light == Light.red;
    for (final s in const [-1.0, 1.0]) {
      final on = active && (s < 0) == blinkOn;
      _bulb(c, x + s * 6.5, y, on, const Color(0xFFFF3B30));
    }
    return;
  }
  c.drawRRect(_rr(x + 1, y + 1.5, 13, 32, 4), _fill(_shade));
  c.drawRRect(_rr(x, y, 13, 32, 4), _fill(_ink));
  final red = light == Light.red || light == Light.redYellow || (light == Light.flashRed && blinkOn);
  final yellow = light == Light.yellow || light == Light.redYellow || (light == Light.flashYellow && blinkOn);
  _bulb(c, x, y - 9.5, red, const Color(0xFFFF3B30));
  _bulb(c, x, y, yellow, const Color(0xFFFFC21F));
  _bulb(c, x, y + 9.5, light == Light.green, const Color(0xFF34D065));
}

void _bulb(Canvas c, double x, double y, bool on, Color color) {
  if (on) c.drawCircle(Offset(x, y), 7, _fill(color.withValues(alpha: .35)));
  c.drawCircle(Offset(x, y), 3.9, _fill(on ? color : const Color(0xFF39424E)));
}

/// Kavşak kolundaki öncelik levhası ya da ışık.
void drawArmSign(Canvas c, Arm a, ArmSign sign, {required bool ring}) {
  if (sign == ArmSign.none) return;
  final pos = armPoint(a, _hw + 15, ring ? 66 : 46);
  if (sign == ArmSign.red || sign == ArmSign.green) {
    drawLightHead(c, pos.dx, pos.dy, sign == ArmSign.red ? Light.red : Light.green, true);
    return;
  }
  c.save();
  c.translate(pos.dx, pos.dy);
  c.drawLine(Offset.zero, const Offset(0, 14), _stroke(_pole, 2.2));
  final white = _fill(Colors.white);
  final red = _fill(_signRed);
  switch (sign) {
    case ArmSign.yield:
      c.drawPath(_poly(3, 13, pi / 2), red);
      c.drawPath(_poly(3, 7.5, pi / 2), white);
    case ArmSign.stop:
      c.drawPath(_poly(8, 12, pi / 8), white);
      c.drawPath(_poly(8, 11, pi / 8), red);
      drawText(c, 'DUR', 7.5, Colors.white, Offset.zero);
    case ArmSign.priority:
      c.drawPath(_poly(4, 13, 0), white);
      c.drawPath(_poly(4, 9, 0), _fill(const Color(0xFFFFC21F)));
    default:
      break;
  }
  c.restore();
}

Path _poly(int n, double r, double rot) {
  final p = Path();
  for (var i = 0; i < n; i++) {
    final x = r * cos(rot + i * 2 * pi / n);
    final y = r * sin(rot + i * 2 * pi / n);
    if (i == 0) {
      p.moveTo(x, y);
    } else {
      p.lineTo(x, y);
    }
  }
  p.close();
  return p;
}

void _drawGate(Canvas c, Gate g, double t) {
  final k = .2 + .8 * glide(g.shut, t).clamp(0.0, 1.0);
  final ex = g.x + g.dx * k;
  final ey = g.y + g.dy * k;
  c.drawLine(Offset(g.x + 2, g.y + 2.5), Offset(ex + 2, ey + 2.5), _stroke(_shade, 4));
  c.drawLine(Offset(g.x, g.y), Offset(ex, ey), _stroke(Colors.white, 4));
  for (var i = 0; i < 5; i += 2) {
    c.drawLine(Offset(g.x + (ex - g.x) * i / 5, g.y + (ey - g.y) * i / 5),
        Offset(g.x + (ex - g.x) * (i + 1) / 5, g.y + (ey - g.y) * (i + 1) / 5), _stroke(const Color(0xFFD8352B), 4));
  }
  c.drawRRect(_rr(g.x, g.y, 9, 9, 2), _fill(_ink));
}

/// Görevli önden ya da arkadan görünür; kolları kuzey-güney yolundan bakan için yandadır.
void _drawOfficer(Canvas c, Officer o, double t) {
  const uniform = Color(0xFF1C2F52);
  const vest = Color(0xFFE6F04A);
  c.save();
  c.translate(o.x, o.y);
  c.drawOval(Rect.fromCenter(center: const Offset(2, 17), width: 22, height: 7), _fill(const Color(0x44000000)));
  final leg = _stroke(uniform, 5);
  c.drawLine(const Offset(-3, 4), const Offset(-3.4, 16), leg);
  c.drawLine(const Offset(3, 4), const Offset(3.4, 16), leg);
  for (final s in const [-1.0, 1.0]) {
    final deg = glide(s < 0 ? o.left : o.right, t) * pi / 180;
    final hx = s * (6 + 14 * sin(deg));
    final hy = -7 + 14 * cos(deg);
    final arm = _stroke(vest, 4.6)..strokeCap = StrokeCap.round;
    c.drawLine(Offset(s * 6, -7), Offset(hx, hy), arm);
    c.drawCircle(Offset(hx, hy), 3, _fill(Colors.white));
  }
  c.drawRRect(_rr(0, -2, 14, 15, 3), _fill(vest));
  c.drawRect(const Rect.fromLTWH(-7, -2, 14, 2.6), _fill(const Color(0xFFC9D0D8)));
  c.drawCircle(const Offset(0, -14), 4.6, _fill(const Color(0xFFE9BE96)));
  c.drawRRect(_rr(0, -18, 10.5, 4.6, 2), _fill(Colors.white));
  c.drawRect(const Rect.fromLTWH(-5.6, -16.4, 11.2, 1.6), _fill(uniform));
  c.restore();
}

void _drawSay(Canvas c, Say s) {
  final tp = _text(s.text, 10.5, Colors.white);
  c.drawRRect(_rr(s.x, s.y, tp.width + 13, tp.height + 6, 7), _fill(const Color(0xE614191F)));
  drawText(c, s.text, 10.5, Colors.white, Offset(s.x, s.y));
}

void _drawRuler(Canvas c, Ruler r, double dx, double dy) {
  c.save();
  c.translate(dx, dy);
  const yellow = Color(0xFFFFC21F);
  final l = _stroke(yellow, 1.8);
  final a = atan2(r.y2 - r.y1, r.x2 - r.x1);
  c.drawLine(Offset(r.x1, r.y1), Offset(r.x2, r.y2), l);
  for (final e in [Offset(r.x1, r.y1), Offset(r.x2, r.y2)]) {
    c.drawLine(Offset(e.dx - sin(a) * 5, e.dy + cos(a) * 5), Offset(e.dx + sin(a) * 5, e.dy - cos(a) * 5), l);
  }
  if (r.text.isNotEmpty) _drawSay(c, Say(r.text, (r.x1 + r.x2) / 2, (r.y1 + r.y2) / 2));
  c.restore();
}

void _drawTick(Canvas c, Tick k) {
  final o = Offset(k.x, k.y);
  c.drawCircle(o, 10, _fill(Colors.white));
  c.drawCircle(o, 8.6, _fill(k.ok ? const Color(0xFF1E9A55) : const Color(0xFFD8352B)));
  final l = _stroke(Colors.white, 2.4)..strokeCap = StrokeCap.round;
  if (k.ok) {
    c.drawPath(
        Path()
          ..moveTo(k.x - 4, k.y + .3)
          ..lineTo(k.x - 1.2, k.y + 3.3)
          ..lineTo(k.x + 4.2, k.y - 3),
        l);
  } else {
    c.drawLine(Offset(k.x - 3.2, k.y - 3.2), Offset(k.x + 3.2, k.y + 3.2), l);
    c.drawLine(Offset(k.x + 3.2, k.y - 3.2), Offset(k.x - 3.2, k.y + 3.2), l);
  }
}

void _drawFog(Canvas c, Fog f, double t) {
  final k = (1 - (t - f.until) / .7).clamp(0.0, 1.0);
  if (k <= 0) return;
  final r = Rect.fromCenter(center: Offset(f.x, f.y), width: f.w, height: f.h);
  c.save();
  c.clipRect(r);
  c.drawRect(r, _fill(Color.fromARGB((245 * k).round(), 88, 101, 116)));
  final l = _stroke(Color.fromARGB((60 * k).round(), 255, 255, 255), 3);
  for (var d = -f.h; d < f.w; d += 14) {
    c.drawLine(Offset(r.left + d, r.bottom), Offset(r.left + d + f.h, r.top), l);
  }
  c.restore();
  if (k > .5 && f.w > 50) drawText(c, 'Görüş yok', 10.5, Colors.white, Offset(f.x, f.y));
}

void _drawRain(Canvas c, double t) {
  c.drawRect(const Rect.fromLTWH(-sceneW / 2, -sceneH / 2, sceneW, sceneH), _fill(const Color(0x33203448)));
  final l = _stroke(const Color(0x80DCE8F5), 1.1);
  for (var i = 0; i < 70; i++) {
    final x = (i * 73.0 + t * 40) % 280 - 140;
    final y = (i * 41.0 + t * 210) % 210 - 105;
    c.drawLine(Offset(x, y), Offset(x + 2, y + 9), l);
  }
}

// --- Kareler ---

/// Zaman çizelgeli sahnenin [t] saniyesindeki hareketli kısmı.
/// [moving] false ise yanıp sönen lambalar yanık çizilir ki duran karede de görünsün.
void drawFilm(Canvas c, Film film, List<Track> tracks, double t, bool moving) {
  final blink = !moving || (t * 3).floor().isEven;
  final flash = (t * 5).floor().isEven ? 0 : 1;
  if (film.night) {
    c.drawRect(const Rect.fromLTWH(-sceneW / 2, -sceneH / 2, sceneW, sceneH), _fill(const Color(0xB3101826)));
  }
  final poses = [for (final k in tracks) k.pose(t)];
  for (var i = 0; i < tracks.length; i++) {
    final m = tracks[i].mover;
    if (!m.cone && m.beam.isEmpty) continue;
    c.save();
    c.translate(poses[i].x, poses[i].y);
    c.rotate(poses[i].a);
    if (m.cone) drawBlindSpots(c);
    drawBeam(c, lastValue(m.beam, t));
    c.restore();
  }
  for (var i = 0; i < tracks.length; i++) {
    final m = tracks[i].mover;
    final p = poses[i];
    if (t < m.appear) continue;
    var left = false;
    var right = false;
    for (final b in m.blinks) {
      if (t < b.from || t > b.to || !blink) continue;
      if (b.side == Side.left) {
        left = true;
      } else {
        right = true;
      }
    }
    c.save();
    c.translate(p.x, p.y);
    c.rotate(p.a);
    drawVehicle(
        c,
        m.kind,
        m.color,
        m.name,
        Look(
          left: left,
          right: right,
          // Soru anında yanan fren lambası doğru cevabı ele verirdi.
          brake: t > .01 && tracks[i].braking(t),
          flash: m.siren ? flash : -1,
          stopLamp: lastValue(m.lamp, t) > .5,
          walk: p.v < 1 ? 0 : (p.x + p.y) * .3,
          heading: p.a,
        ));
    if (m is Trip && t <= 0) drawTurnHint(c, m.turn);
    c.restore();
  }
  for (final s in film.stage) {
    if (s is Lamp) {
      var light = Light.off;
      for (final f in s.phases) {
        if (f.t <= t) light = f.light;
      }
      drawLightHead(c, s.x, s.y, light, blink, rail: s.rail);
    } else if (s is Gate) {
      _drawGate(c, s, t);
    } else if (s is Officer) {
      _drawOfficer(c, s, t);
    }
  }
  if (film.rain) _drawRain(c, t);
  for (final s in film.stage) {
    if (s is Fog) _drawFog(c, s, t);
  }
  for (final s in film.stage) {
    if (s is Ruler && t >= s.from && t <= s.to) {
      var dx = 0.0;
      var dy = 0.0;
      if (s.follow >= 0) {
        final start = tracks[s.follow].pose(s.from);
        dx = poses[s.follow].x - start.x;
        dy = poses[s.follow].y - start.y;
      }
      _drawRuler(c, s, dx, dy);
    } else if (s is Say && t >= s.from && t <= s.to) {
      _drawSay(c, s);
    } else if (s is Tick && t >= s.from && t <= s.to) {
      _drawTick(c, s);
    }
  }
}

/// Sıralı kavşak sahnesinin durağan zemini.
void drawCrossing(Canvas c, RoadScene s) {
  drawGrass(c);
  drawCross(
      c,
      Cross(
        closed: s.closed,
        ring: s.roundabout,
        rails: s.rails,
        median: s.median,
        zebras: s.crosswalk ? const {Arm.south} : const {},
        stops: {
          for (final a in Arm.values)
            if (s.signs[a] != ArmSign.priority) a
        },
      ));
  for (final e in s.signs.entries) {
    drawArmSign(c, e.key, e.value, ring: s.roundabout);
  }
}

/// Sıralı sahnede geçen adım sayısı (yaya dahil).
int crossingSteps(RoadScene s) => s.actors.length - s.waits.length + (s.crosswalk ? 1 : 0);

PathMetric actorPath(RoadScene s, Actor a) =>
    (a.inside ? _insidePath() : _crossPath(a.turn, s.roundabout)).computeMetrics().first;

/// Sıralı sahnenin hareketli kısmı; [t] 0 ile 1 arasındadır.
void drawActors(Canvas c, RoadScene s, List<PathMetric> paths, double t, bool moving, bool showOrder) {
  final steps = crossingSteps(s);
  final flash = (t * steps * 9).floor().isEven ? 0 : 1;
  final blink = !moving || (t * steps * 5).floor().isEven;
  double seg(int i) => (t * steps - i).clamp(0.0, 1.0);
  var step = 0;
  if (s.crosswalk) {
    final p = seg(0);
    c.save();
    c.translate(-_hw - 9 + p * (_hw * 2 + 20), _hw + 15);
    c.rotate(pi / 2);
    drawVehicle(c, Kind.person, kirmizi, '', Look(walk: p * 18));
    c.restore();
    step = 1;
  }
  for (var i = 0; i < s.actors.length; i++) {
    final a = s.actors[i];
    final waits = s.waits.contains(i);
    final p = waits ? 0.0 : Curves.easeIn.transform(seg(step));
    if (!waits) step++;
    final m = paths[i];
    // Yaya geçidi varsa araç geçidin gerisinde bekler.
    final home = a.inside ? 0.0 : (s.crosswalk && a.from == Arm.south ? 88.0 : 100.0);
    final tan = m.getTangentForOffset(home + (m.length - home) * p)!;
    // Kavşağın içindeki aracın yolu düzlemin kendi ekseninde tanımlıdır.
    final base = a.inside ? 0.0 : _armAngle(a.from);
    final heading = atan2(tan.vector.dy, tan.vector.dx) + pi / 2;
    c.save();
    c.rotate(base);
    c.translate(tan.position.dx, tan.position.dy);
    c.rotate(heading);
    // Dönel kavşaktan çıkarken sağa sinyal verilir.
    final leaving = s.roundabout && a.turn != Turn.straight && p > .45;
    drawVehicle(
        c,
        a.kind,
        a.color,
        a.name,
        Look(
          left: blink && !leaving && (a.turn == Turn.left || a.turn == Turn.back),
          right: blink && (leaving || a.turn == Turn.right),
          brake: !a.inside && p == 0,
          flash: a.siren ? flash : -1,
          heading: base + heading,
        ));
    // Animasyondan önce de dönüş yönü anlaşılsın.
    if (p < .15) drawTurnHint(c, a.turn);
    c.restore();
  }
  if (!showOrder || s.crosswalk || s.actors.length < 2) return;
  for (var i = 0; i < s.actors.length; i++) {
    if (s.waits.contains(i)) continue;
    final a = s.actors[i];
    final o = a.inside ? Offset.zero : armPoint(a.from, -_lane, 58);
    c.drawCircle(o, 9.5, _fill(Colors.white));
    c.drawCircle(o, 8, _fill(_ink));
    drawText(c, '${i + 1}', 11, Colors.white, o);
  }
}
