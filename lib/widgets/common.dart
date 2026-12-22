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
        tween: Tween(begin: 0, end: value.clamp(0, 1).toDouble()),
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
    // Damalı bitiş çizgisi
    const cells = 5;
    final cell = s.height / cells;
    for (var row = 0; row < cells; row++) {
      for (var col = 0; col < 2; col++) {
        c.drawRect(
            Rect.fromLTWH(s.width - (col + 1) * cell, row * cell, cell, cell),
            Paint()..color = (row + col).isEven ? const Color(0xFFE8ECF1) : const Color(0xFF1B222C));
      }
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

// --- Yol ve levha parçaları ---

/// Asfalt kart. Bir ekranda yalnızca bir tane bulunur ve o ekranın asıl adımını taşır.
class RoadCard extends StatelessWidget {
  const RoadCard({super.key, required this.children, this.action, this.onAction});
  final List<Widget> children;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: context.road, borderRadius: BorderRadius.circular(16)),
        child: CustomPaint(
          painter: const _LaneArrow(),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ...children,
              if (action != null) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Yol.sari, foregroundColor: Yol.asfalt),
                    onPressed: onAction,
                    child: Text(action!, textAlign: TextAlign.center),
                  ),
                ),
              ],
            ]),
          ),
        ),
      );
}

/// Yere boyanmış, aşınmış düz ok. Yazının okunmasını etkilemeyecek kadar soluktur.
class _LaneArrow extends CustomPainter {
  const _LaneArrow();

  @override
  void paint(Canvas c, Size s) {
    final x = s.width * .72;
    final p = Paint()..color = const Color(0x0DFFFFFF);
    c.drawPath(
        Path()
          ..moveTo(x, 8)
          ..lineTo(x + 34, 74)
          ..lineTo(x + 11, 74)
          ..lineTo(x + 11, s.height)
          ..lineTo(x - 11, s.height)
          ..lineTo(x - 11, 74)
          ..lineTo(x - 34, 74)
          ..close(),
        p);
  }

  @override
  bool shouldRepaint(_LaneArrow o) => false;
}

/// Yön levhası: düz zemin, içeride beyaz kenar çizgisi.
class LevhaPlate extends StatelessWidget {
  const LevhaPlate({
    super.key,
    required this.color,
    required this.child,
    this.onTap,
    this.borderColor = Colors.white,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  });
  final Color color, borderColor;
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Material(
        color: color,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: DecoratedBox(
              decoration: BoxDecoration(
                  border: Border.all(color: borderColor, width: 1.6), borderRadius: BorderRadius.circular(7)),
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      );
}

enum GlyphShape { daire, dikdortgen, sekizgen, ucgen, baklava }

/// Levha biçiminde simge. Biçim ve renk gerçek levha ailelerinden gelir:
/// daire ve dikdörtgen düz zeminli, sekizgen kırmızı, üçgen kırmızı kenarlı, baklava sarıdır.
class SignGlyph extends StatelessWidget {
  const SignGlyph(this.icon,
      {super.key, this.shape = GlyphShape.daire, this.color = Yol.mavi, this.size = 44, this.faded = false});
  final IconData icon;
  final GlyphShape shape;
  final Color color;
  final double size;

  /// Henüz kazanılmamış ya da boş durum için gri çizim.
  final bool faded;

  @override
  Widget build(BuildContext context) {
    final light = shape == GlyphShape.ucgen || shape == GlyphShape.baklava;
    final triangle = shape == GlyphShape.ucgen;
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _GlyphPainter(
            shape,
            faded ? context.c.surfaceContainerHighest : color,
            faded ? context.c.outline : null,
            context.c.outline,
          ),
          child: Align(
            alignment: Alignment(0, triangle ? .36 : 0),
            child: Icon(icon,
                size: size * (triangle ? .36 : .5),
                color: faded ? context.c.onSurfaceVariant : (light ? Yol.asfalt : Colors.white)),
          ),
        ),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.shape, this.color, this.fadedLine, this.hairline);
  final GlyphShape shape;
  final Color color;
  final Color? fadedLine;
  final Color hairline;

  Path _path(Size s, double inset) {
    final r = s.width / 2;
    Path poly(int n, double radius, double rot, double cy) {
      final p = Path();
      for (var i = 0; i < n; i++) {
        final a = rot + i * 2 * pi / n;
        final x = r + radius * cos(a), y = cy + radius * sin(a);
        i == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
      }
      return p..close();
    }

    return switch (shape) {
      GlyphShape.daire => Path()..addOval(Rect.fromCircle(center: Offset(r, r), radius: r - inset)),
      GlyphShape.dikdortgen => Path()
        ..addRRect(RRect.fromRectAndRadius(
            (Offset.zero & s).deflate(inset), Radius.circular(max(2, s.width * .16 - inset * .6)))),
      GlyphShape.sekizgen => poly(8, (r - inset) / cos(pi / 8), pi / 8, r),
      GlyphShape.baklava => poly(4, r - inset * 1.4, 0, r),
      GlyphShape.ucgen => poly(3, s.width * .55 - inset * 2, -pi / 2, s.width * .6),
    };
  }

  @override
  void paint(Canvas c, Size s) {
    final w = s.width;
    void fill(double inset, Color color) => c.drawPath(_path(s, inset), Paint()..color = color);
    void line(double inset, double width, Color color) => c.drawPath(
        _path(s, inset),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = width
          ..color = color);

    final gray = fadedLine;
    if (gray != null) {
      fill(1, color);
      line(1, 1.4, gray);
      return;
    }
    switch (shape) {
      case GlyphShape.ucgen:
        fill(1, Colors.white);
        line(w * .05, w * .1, color);
      case GlyphShape.baklava:
        fill(1, Colors.white);
        line(1, 1.2, hairline);
        fill(w * .1, color);
      case GlyphShape.daire || GlyphShape.dikdortgen || GlyphShape.sekizgen:
        fill(0, color);
        line(w * .075, w * .04, Colors.white);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter o) =>
      o.shape != shape || o.color != color || o.fadedLine != fadedLine || o.hairline != hairline;
}

/// Dersin levha simgesi.
class TopicGlyph extends StatelessWidget {
  const TopicGlyph(this.topic, {super.key, this.size = 40});
  final Topic topic;
  final double size;

  @override
  Widget build(BuildContext context) =>
      SignGlyph(topicIcon(topic), shape: GlyphShape.dikdortgen, color: Yol.ders(topic), size: size);
}

/// Bölüm başlığı; altında isteğe bağlı kısa açıklama.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.note});
  final String title;
  final String? note;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 28, bottom: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Semantics(header: true, child: Text(title, style: context.t.titleLarge)),
          if (note != null) ...[const SizedBox(height: 2), Text(note!, style: context.soft)],
        ]),
      );
}

/// Sarı zeminli küçük sayı ya da kısa durum yazısı.
class CountBadge extends StatelessWidget {
  const CountBadge(this.text, {super.key, this.semanticsLabel});
  final String text;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: Yol.sari, borderRadius: BorderRadius.circular(6)),
        child: Text(text,
            semanticsLabel: semanticsLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.t.labelLarge!.copyWith(fontSize: 14, color: Yol.asfalt)),
      );
}

/// Eşit yükseklikli ızgara. Sütun sayısı genişliğe ve yazı boyutuna göre 1 ile [maxColumns]
/// arasında seçilir; tek sütunda [itemBuilder] geniş düzen için `wide: true` alır.
/// İçine LayoutBuilder kullanan parça konmaz (yükseklik önceden ölçülür).
class EqualGrid extends StatelessWidget {
  const EqualGrid(
      {super.key, required this.count, required this.itemBuilder, this.minWidth = 118, this.maxColumns = 4});
  final int count;
  final Widget Function(BuildContext context, int index, bool wide) itemBuilder;
  final double minWidth;
  final int maxColumns;
  static const gap = 10.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        var cols = ((box.maxWidth + gap) / (minWidth * scale + gap)).floor().clamp(1, maxColumns);
        // Son satırda tek başına kalan parça olmasın.
        if (cols == 3 && count.isEven && count % 3 != 0) cols = 2;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < count; i += cols) ...[
            if (i > 0) const SizedBox(height: gap),
            if (cols == 1)
              itemBuilder(context, i, true)
            else
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var k = 0; k < cols; k++) ...[
                    if (k > 0) const SizedBox(width: gap),
                    Expanded(child: i + k < count ? itemBuilder(context, i + k, false) : const SizedBox.shrink()),
                  ],
                ]),
              ),
          ],
        ]);
      });
}

/// Izgaradaki giriş: levha simgesi, ad, kısa bilgi ve isteğe bağlı sayı.
class FeatureTile extends StatelessWidget {
  const FeatureTile({
    super.key,
    required this.glyph,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
    this.wide = false,
  });
  final Widget glyph;
  final String title, subtitle;
  final VoidCallback onTap;
  final String? badge;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: context.t.titleMedium!.copyWith(fontSize: 17)),
      const SizedBox(height: 2),
      Text(subtitle, style: context.soft.copyWith(fontSize: 14, height: 1.3)),
    ]);
    return Panel(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: wide
          ? Row(children: [
              glyph,
              const SizedBox(width: 14),
              Expanded(child: text),
              if (badge != null) ...[const SizedBox(width: 8), CountBadge(badge!)],
            ])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                glyph,
                const SizedBox(width: 8),
                Expanded(
                  child: badge == null
                      ? const SizedBox.shrink()
                      : Align(alignment: Alignment.topRight, heightFactor: 1, child: CountBadge(badge!)),
                ),
              ]),
              const SizedBox(height: 12),
              text,
            ]),
    );
  }
}

/// Kart içinde simgeli satır.
class LinkRow extends StatelessWidget {
  const LinkRow({super.key, required this.glyph, required this.title, required this.subtitle, required this.onTap});
  final Widget glyph;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            glyph,
            const SizedBox(width: 14),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: context.t.titleMedium),
              Text(subtitle, style: context.soft),
            ])),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, color: context.c.onSurfaceVariant),
          ]),
        ),
      );
}

/// Kilometre sayacı biçiminde sayı.
class Odometer extends StatelessWidget {
  const Odometer(this.value, {super.key, this.digits = 5, this.label});
  final int value, digits;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final raw = '$value';
    final text = raw.padLeft(digits, '0');
    final lead = text.length - raw.length;
    return Semantics(
      label: label ?? raw,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < text.length; i++)
            Container(
              margin: EdgeInsets.only(right: i == text.length - 1 ? 0 : 3),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
              decoration: BoxDecoration(color: const Color(0xFF0E1319), borderRadius: BorderRadius.circular(4)),
              child: Text(text[i],
                  style: context.t.displaySmall!.copyWith(
                      fontSize: 34,
                      height: 1.1,
                      color: i < lead ? const Color(0xFF8793A3) : Yol.cizgi,
                      fontFeatures: const [FontFeature.tabularFigures()])),
            ),
        ]),
      ),
    );
  }
}
