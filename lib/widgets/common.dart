import 'dart:math';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme.dart';

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(16), this.color});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color? color;

  @override
  Widget build(BuildContext context) => Material(
        color: color ?? context.c.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      );
}

class SignImage extends StatelessWidget {
  const SignImage(this.id, {super.key, this.size = 120, this.label});
  final String id;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) => SvgPicture.asset('assets/levhalar/$id.svg',
      width: size, height: size, fit: BoxFit.contain, semanticsLabel: label ?? 'Trafik işareti');
}

class LightImage extends StatelessWidget {
  const LightImage(this.id, {super.key, this.size = 56, this.label});
  final String id;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) => Container(
        width: size * 1.5,
        height: size * 1.5,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: const Color(0xFF0E1319), borderRadius: BorderRadius.circular(14)),
        child: SvgPicture.asset('assets/gostergeler/$id.svg',
            width: size, height: size, semanticsLabel: label ?? 'Gösterge ışığı'),
      );
}

IconData topicIcon(Topic t) => switch (t) {
      Topic.trafik => Icons.traffic_outlined,
      Topic.ilkyardim => Icons.medical_services_outlined,
      Topic.motor => Icons.settings_outlined,
      Topic.adab => Icons.handshake_outlined,
    };

/// Yol üzerinde ilerleyen araçla gösterilen yüzde.
class RoadProgress extends StatelessWidget {
  const RoadProgress(this.value, {super.key, this.height = 34});
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0, 1)),
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, v, _) => CustomPaint(size: Size(double.infinity, height), painter: _RoadPainter(v)),
      );
}

class _RoadPainter extends CustomPainter {
  _RoadPainter(this.v);
  final double v;

  @override
  void paint(Canvas c, Size s) {
    final r = RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(8));
    c.clipRRect(r);
    c.drawRRect(r, Paint()..color = const Color(0xFF39424F));
    final x = 38 + (s.width - 44) * v;
    c.drawRect(Rect.fromLTWH(0, 0, x, s.height), Paint()..color = const Color(0xFF4A5665));
    final dash = Paint()..strokeWidth = 3;
    for (var d = 8.0; d < s.width; d += 24) {
      c.drawLine(Offset(d, s.height / 2), Offset(min(d + 13, s.width), s.height / 2),
          dash..color = d < x ? Yol.sari : const Color(0x66FFFFFF));
    }
    // Araç, üstten görünüş
    final car = Rect.fromCenter(center: Offset(x - 14, s.height / 2), width: 36, height: 19);
    c.drawRRect(RRect.fromRectAndRadius(car, const Radius.circular(6)), Paint()..color = Colors.white);
    final g = Paint()..color = const Color(0xFF26313E);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(car.left + 21, car.top + 3, 6, 13), const Radius.circular(2)), g);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(car.left + 5, car.top + 3, 4, 13), const Radius.circular(2)), g);
  }

  @override
  bool shouldRepaint(_RoadPainter o) => o.v != v;
}

class Bar extends StatelessWidget {
  const Bar(this.value, {super.key, this.color, this.height = 7});
  final double value;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: LinearProgressIndicator(
            value: value.clamp(0, 1),
            minHeight: height,
            color: color ?? context.c.primary,
            backgroundColor: context.c.surfaceContainerHighest),
      );
}

String trDate(DateTime d) {
  const m = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}

String mmss(int s) => '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

void push(BuildContext context, Widget w) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));

/// Geniş ekranda içeriği ortalar.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 680), child: child));
}
