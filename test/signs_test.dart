import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serit/data/lights.dart';
import 'package:serit/data/signs.dart';

/// Görseli uygulamanın çizim motoruyla 100x100 çizer; arka plandan ayrılan piksel oranını verir.
Future<double> coverage(String path, ui.Color background) async {
  final info = await vg.loadPicture(SvgStringLoader(File(path).readAsStringSync()), null);
  final rec = ui.PictureRecorder();
  final c = ui.Canvas(rec)
    ..drawColor(background, ui.BlendMode.src)
    ..scale(100 / info.size.width, 100 / info.size.height)
    ..drawPicture(info.picture);
  c.save();
  final image = await rec.endRecording().toImage(100, 100);
  final d = (await image.toByteData())!.buffer.asUint8List();
  final bg = [(background.r * 255).round(), (background.g * 255).round(), (background.b * 255).round()];
  var n = 0;
  for (var i = 0; i < d.length; i += 4) {
    if ((d[i] - bg[0]).abs() + (d[i + 1] - bg[1]).abs() + (d[i + 2] - bg[2]).abs() > 60) n++;
  }
  return n / 10000;
}

void main() {
  testWidgets('her levha beyaz kartta görünür', (t) async {
    await t.runAsync(() async {
      final low = <String>[];
      for (final s in trafficSigns) {
        final c = await coverage(s.asset, const ui.Color(0xFFFFFFFF));
        if (c < .15) low.add('${s.id} ${s.name} $c');
      }
      expect(low, isEmpty);
    });
  });

  testWidgets('her gösterge ışığı koyu zeminde görünür', (t) async {
    await t.runAsync(() async {
      for (final l in dashLights) {
        expect(await coverage(l.asset, const ui.Color(0xFF0E1319)), greaterThan(.04), reason: l.id);
      }
    });
  });
}
