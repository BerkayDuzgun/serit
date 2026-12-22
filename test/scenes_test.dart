import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:serit/data/scenes.dart';
import 'package:serit/theme.dart';
import 'package:serit/widgets/scene_view.dart';

void main() {
  for (final id in scenes.keys) {
    testWidgets('sahne $id çiziliyor ve sonunda duruyor', (t) async {
      t.view.physicalSize = const Size(360, 720);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      for (final play in [false, true]) {
        await t.pumpWidget(MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(body: SingleChildScrollView(child: SceneView(id, play: play))),
        ));
        for (var i = 0; i < 60; i++) {
          await t.pump(const Duration(milliseconds: 300));
          expect(t.takeException(), isNull, reason: '$id $play $i');
        }
        expect(t.binding.transientCallbackCount, 0, reason: '$id bitmiyor');
      }
    });
  }
}
