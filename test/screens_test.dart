import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:serit/core/store.dart';
import 'package:serit/data/bank.dart';
import 'package:serit/data/lessons.dart';
import 'package:serit/data/models.dart';
import 'package:serit/data/parser.dart';
import 'package:serit/data/signs.dart';
import 'package:serit/main.dart';
import 'package:serit/screens/achievements.dart';
import 'package:serit/screens/daily.dart';
import 'package:serit/screens/driving.dart';
import 'package:serit/screens/exam.dart';
import 'package:serit/screens/guide.dart';
import 'package:serit/screens/practice.dart';
import 'package:serit/screens/search.dart';
import 'package:serit/screens/settings.dart';
import 'package:serit/screens/sign_rush.dart';
import 'package:serit/screens/study.dart';
import 'package:serit/screens/tactics.dart';
import 'package:serit/screens/topic_tests.dart';
import 'package:serit/theme.dart';
import 'package:serit/widgets/common.dart';
import 'package:shared_preferences/shared_preferences.dart';

final bank = QuestionBank([
  for (final t in Topic.values)
    for (final f in t.files) ...parseQuestions(File('assets/sorular/$f.txt').readAsStringSync(), t),
  ...signQuestions(),
  ...signMeaningQuestions(),
]);

final lessons = parseLessons(File('assets/dersler/dersler.txt').readAsStringSync());

Future<void> setUpStore({bool onboarded = true}) async {
  SharedPreferences.setMockInitialValues({});
  AppStore.I = AppStore(await SharedPreferences.getInstance(), bank)..onboarded = onboarded;
}

Widget app(Widget home, {double scale = 1, Brightness brightness = Brightness.light}) => MaterialApp(
      theme: buildTheme(brightness),
      locale: const Locale('tr'),
      supportedLocales: const [Locale('tr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (c, child) =>
          MediaQuery(data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
      home: home,
    );

void screen(WidgetTester t, double w, double h) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = Size(w, h);
  addTearDown(t.view.reset);
}

/// Bekleyen kayıt zamanlayıcısını bitirir ve ekranı kapatır.
Future<void> close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 3));
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Taşma ölçümü gerçek yazı tipiyle anlamlıdır.
    for (final (family, files) in [
      ('Barlow', ['Barlow-Regular', 'Barlow-Medium', 'Barlow-SemiBold', 'Barlow-Bold']),
      ('Barlow Semi Condensed', ['BarlowSemiCondensed-SemiBold', 'BarlowSemiCondensed-Bold']),
    ]) {
      final l = FontLoader(family);
      for (final f in files) {
        l.addFont(File('assets/fonts/$f.ttf').readAsBytes().then((b) => ByteData.sublistView(b)));
      }
      await l.load();
    }
  });

  ActiveExam exam() => ActiveExam(
        ids: [for (final q in bank.of(Topic.adab).take(50)) q.id],
        seed: 1,
        remaining: examDuration.inSeconds,
      );

  testWidgets('alıştırma: sonraki soruya çift dokunmak yeni soruyu cevaplamaz', (t) async {
    await setUpStore();
    screen(t, 412, 892);
    final qs = bank.of(Topic.adab).take(3).toList();
    await t.pumpWidget(app(PracticeScreen(title: 'Test', questions: qs)));
    await t.tap(find.text(qs[0].options[0]));
    await t.pumpAndSettle();
    final at = t.getCenter(find.text('Sonraki soru'));
    await t.tapAt(at);
    await t.pump(const Duration(milliseconds: 80));
    await t.tapAt(at);
    await t.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    expect(AppStore.I.stats.containsKey(qs[1].id), isFalse);
    await close(t);
  });

  testWidgets('sınav: şıkka hızlı çift dokunmak cevabı silmez', (t) async {
    await setUpStore();
    screen(t, 412, 892);
    final e = exam();
    await t.pumpWidget(app(ExamScreen(e)));
    await t.pump();
    final option = find.text(bank.byId[e.ids[0]]!.options[0]);
    await t.tap(option);
    await t.pump(const Duration(milliseconds: 60));
    await t.tap(option);
    await t.pump();
    expect(e.answers[e.ids[0]], 0);
    await close(t);
  });

  testWidgets('sınav: soru listesi ekran okuyucuyla kullanılır', (t) async {
    final semantics = t.ensureSemantics();
    await setUpStore();
    screen(t, 412, 892);
    final e = exam();
    await t.pumpWidget(app(ExamScreen(e)));
    await t.pump();
    await t.tap(find.byIcon(Icons.grid_view));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    t.semantics.tap(find.semantics.byLabel('Soru 12, boş'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(e.index, 11);
    await close(t);
    semantics.dispose();
  });

  testWidgets('levha turu: süre bitince rekor saklanır, yanlışlar listeye eklenmez', (t) async {
    await setUpStore();
    screen(t, 320, 1400);
    var time = Duration.zero;
    await t.pumpWidget(app(SignRushScreen(elapsed: () => time), scale: 1.3));
    await t.tap(find.text('Başla'));
    await t.pump();
    Question shown() =>
        bank.byId['lv_${t.widget<SignImage>(find.byType(SignImage)).id}']!;
    await t.tap(find.text(shown().options[0]));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('1 doğru'), findsOneWidget);
    final second = shown();
    await t.tap(find.text(second.options[1]));
    await t.pump(const Duration(milliseconds: 400));
    // Doğrusu okunabilsin diye yanlışta soru hemen değişmez.
    expect(shown().id, second.id);
    await t.pump(const Duration(seconds: 2));
    expect(shown().id, isNot(second.id));
    time = const Duration(seconds: 61);
    await t.pump(const Duration(seconds: 2));
    expect(find.text('Yeni rekor!'), findsOneWidget);
    expect(find.text(second.options[0]), findsOneWidget);
    expect(AppStore.I.rushBest, 1);
    expect(AppStore.I.stats, isEmpty);
    expect(t.takeException(), isNull);
    await close(t);
  });

  // Dar ekran ve 2 kat yazı: taşma olursa Flutter hata verir ve test düşer.
  for (final (w, h, scale) in [(320.0, 568.0, 2.0), (360.0, 640.0, 1.3), (412.0, 892.0, 1.0), (900.0, 420.0, 1.0)]) {
    final size = '${w.toInt()}x${h.toInt()} yazı x$scale';

    testWidgets('taşma yok, ana sekmeler ($size)', (t) async {
      await setUpStore();
      AppStore.I
        ..textScale = scale
        ..finishedSessions = 1;
      for (final q in bank.all.take(120)) {
        AppStore.I.answer(q.id, q.id.hashCode % 3 != 0);
      }
      screen(t, w, h);
      await t.pumpWidget(const SeritApp());
      await t.pump(const Duration(seconds: 1));
      for (final tab in ['Çalış', 'Levhalar', 'İlerleme', 'Bugün']) {
        await t.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)));
        await t.pump(const Duration(seconds: 1));
        expect(t.takeException(), isNull, reason: tab);
      }
      await close(t);
    });

    testWidgets('taşma yok, tanıtım ($size)', (t) async {
      await setUpStore(onboarded: false);
      AppStore.I.textScale = scale;
      screen(t, w, h);
      await t.pumpWidget(const SeritApp());
      await t.pump(const Duration(seconds: 1));
      for (var i = 0; i < 3; i++) {
        await t.drag(find.byType(PageView), Offset(-w * .8, 0));
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        expect(t.takeException(), isNull, reason: 'sayfa ${i + 2}');
      }
      await close(t);
    });

    testWidgets('taşma yok, öteki ekranlar ($size)', (t) async {
      await setUpStore();
      screen(t, w, h);
      final scene = bank.all.firstWhere((q) => q.scene != null);
      final sign = bank.all.firstWhere((q) => q.sign != null);
      final e = exam();
      final record = AppStore.I.finishExam(exam()..answers.addAll({for (final id in e.ids.take(30)) id: 0}));
      for (final (name, view) in <(String, Widget)>[
        ('sınav', ExamScreen(e)),
        ('sonuç', ResultScreen(exam: e, record: record)),
        ('kavşak', PracticeScreen(title: 'Kavşaklar', questions: [scene])),
        ('levha', PracticeScreen(title: 'Levhalar', questions: [sign])),
        ('sınav listesi', const ExamIntro()),
        ('günün sınavı', const DailyScreen()),
        ('konu testleri', const TopicTestsScreen()),
        for (final t in Topic.values) ('${t.title} testleri', TopicTestsScreen(topic: t)),
        ('levha turu', const SignRushScreen()),
        ('rehber', const GuideScreen()),
        ('başarılar', const AchievementsScreen()),
        ('arama', const SearchScreen()),
        for (final l in lessons) ('ders ${l.id}', LessonScreen(l)),
        ('taktikler', const TacticsScreen()),
        ('direksiyon', const DrivingScreen()),
        ('ayarlar', const SettingsScreen()),
      ]) {
        for (final b in Brightness.values) {
          await t.pumpWidget(app(KeyedSubtree(key: UniqueKey(), child: view), scale: scale, brightness: b));
          await t.pump(const Duration(seconds: 1));
          expect(t.takeException(), isNull, reason: name);
        }
      }
      await close(t);
    });
  }

}
