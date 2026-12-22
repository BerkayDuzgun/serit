import 'dart:async';

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import '../core/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/scene_view.dart';

/// AppBar'ı olmayan ekranlarda durum ve gezinme çubuğu simgelerini temaya uydurur.
/// [navBar], alt gezinme çubuğunun arkasında görünmesi gereken renktir.
SystemUiOverlayStyle systemBars(BuildContext context, Color navBar) {
  final icons = context.dark ? Brightness.light : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: icons,
    statusBarBrightness: Theme.of(context).brightness,
    systemNavigationBarColor: navBar,
    systemNavigationBarIconBrightness: icons,
    systemNavigationBarContrastEnforced: false,
  );
}

/// İlk açılış: tanıtım, özellikler, reklam sözü, sınav tarihi ve günlük hedef.
class Onboarding extends StatefulWidget {
  const Onboarding({super.key});
  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  static const pageCount = 4;

  final pages = PageController();
  int page = 0;
  DateTime? date;
  int goal = 30;

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void _go(int to) {
    if (MediaQuery.disableAnimationsOf(context)) {
      pages.jumpToPage(to);
    } else {
      pages.animateToPage(to, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
    }
  }

  void _finish() {
    AppStore.I.update(() {
      AppStore.I
        ..examDate = date
        ..dailyGoal = goal
        ..onboarded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final last = page == pageCount - 1;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemBars(context, context.c.surface),
      child: PopScope(
        canPop: page == 0,
        onPopInvokedWithResult: (did, _) {
          if (!did) _go(page - 1);
        },
        child: Scaffold(
          body: SafeArea(
            child: PageWidth(
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 12, 0),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(children: [
                      Expanded(child: Text('Şerit', style: context.t.headlineMedium)),
                      if (!last)
                        TextButton(
                          style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
                          onPressed: _finish,
                          child: const Text('Atla'),
                        ),
                    ]),
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: pages,
                    onPageChanged: (i) => setState(() => page = i),
                    children: [
                      const _IntroPage(),
                      const _FeaturesPage(),
                      const _PromisePage(),
                      _PlanPage(
                        date: date,
                        goal: goal,
                        onDate: (d) => setState(() => date = d),
                        onGoal: (g) => setState(() => goal = g),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                  child: Column(children: [
                    _LaneDots(page, pageCount),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: last ? _finish : () => _go(page + 1),
                        child: Text(last ? 'Çalışmaya başla' : 'Devam'),
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sayfa göstergesi; şerit çizgisi gibi kesikli.
class _LaneDots extends StatelessWidget {
  const _LaneDots(this.page, this.count);
  final int page, count;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Sayfa ${page + 1} / $count',
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < count; i++)
            Container(
              width: 24,
              height: 5,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                  color: i == page ? context.c.primary : context.c.outline,
                  borderRadius: BorderRadius.circular(2)),
            ),
        ]),
      );
}

/// Sığarsa ortalanan, sığmazsa kayan sayfa gövdesi.
class _PageBody extends StatelessWidget {
  const _PageBody({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight, minWidth: box.maxWidth),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                      header: true,
                      child: Text(title, style: context.t.displaySmall!.copyWith(fontSize: 34))),
                  const SizedBox(height: 10),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      );
}

class _IntroPage extends StatefulWidget {
  const _IntroPage();
  @override
  State<_IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<_IntroPage> {
  Timer? timer;
  bool play = false;

  @override
  void initState() {
    super.initState();
    // Araçlar yola çıkmadan önce kavşak bir an görülsün.
    timer = Timer(const Duration(milliseconds: 900), () => setState(() => play = true));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _PageBody(title: 'Ehliyet sınavına görerek hazırlan', children: [
        Text('Kim önce geçer? Animasyonlu sorularda kavşağı izler, doğru sırayı görürsün.',
            style: context.t.bodyLarge),
        const SizedBox(height: 20),
        Text('Eşit kavşakta sağdan gelen önce geçer', style: context.t.titleMedium),
        const SizedBox(height: 8),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(children: [
              SceneView('sagdan', play: play),
              // "Tekrar izle" düğmesi gelince içerik kaymasın.
              if (!play) const SizedBox(height: 48),
            ]),
          ),
        ),
      ]);
}

/// Uygulamada neler olduğunu kısaca gösterir.
class _FeaturesPage extends StatelessWidget {
  const _FeaturesPage();

  @override
  Widget build(BuildContext context) {
    Widget row(Widget glyph, String title, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            glyph,
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: context.t.titleMedium),
                const SizedBox(height: 2),
                Text(text, style: context.soft),
              ]),
            ),
          ]),
        );
    return _PageBody(title: 'Önce öğren, sonra çöz', children: [
      row(const SignGlyph(Icons.menu_book, shape: GlyphShape.dikdortgen), 'Konu konu ilerle',
          'Kısa anlatımı oku ya da dinle, ardından 10 soruluk testlerle pekiştir.'),
      row(const SignGlyph(Icons.timer_outlined), 'Her gün yeni bir sınav',
          'Günün sınavı, numaralı denemeler ve kısa mini sınavlar.'),
      row(const SignGlyph(Icons.priority_high, shape: GlyphShape.ucgen, color: Yol.kirmizi),
          'Levhalar ve göstergeler', 'Kartlarla ezberle, testle dene.'),
      row(const SignGlyph(Icons.replay, shape: GlyphShape.sekizgen, color: Yol.kirmizi), 'Yanlışların kaybolmaz',
          'Yanlış yaptığın sorular zamanı gelince yeniden karşına çıkar.'),
      row(const SignGlyph(Icons.directions_car, shape: GlyphShape.dikdortgen, color: Color(0xFFA85510)),
          'Direksiyon sınavı da var', 'Yazılı sınavdan sonraki adım için hazırlık notları.'),
    ]);
  }
}

class _PromisePage extends StatelessWidget {
  const _PromisePage();

  @override
  Widget build(BuildContext context) {
    Widget row(IconData icon, String title, String text) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: context.c.primary, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: context.t.titleMedium),
                const SizedBox(height: 2),
                Text(text, style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
              ]),
            ),
          ]),
        );
    return _PageBody(title: 'Soru çözerken reklam yok', children: [
      Text('Şerit reklamla ücretsiz kalıyor, ama reklam çalışmanı bölmez.', style: context.t.bodyLarge),
      const SizedBox(height: 16),
      Panel(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(children: [
          row(Icons.do_not_disturb_on_outlined, 'Soru ve ders ekranı reklamsız',
              'Reklam yalnızca ana sayfalarda, listelerde ve bazı testlerin bitiminde çıkar.'),
          const Divider(),
          row(Icons.lock_open_outlined, 'Abonelik ve üyelik yok',
              'Bütün sorular ve denemeler herkese açık. Ücretli bölüm yok.'),
          const Divider(),
          row(Icons.wifi_off_outlined, 'İnternet gerekmez',
              'Sorular, dersler ve levhalar telefonunda durur.'),
        ]),
      ),
    ]);
  }
}

class _PlanPage extends StatelessWidget {
  const _PlanPage({required this.date, required this.goal, required this.onDate, required this.onGoal});
  final DateTime? date;
  final int goal;
  final ValueChanged<DateTime?> onDate;
  final ValueChanged<int> onGoal;

  String get _plan {
    final d = date;
    if (d == null) return 'İkisini de sonradan değiştirebilirsin.';
    final now = DateTime.now();
    final left = DateTime.utc(d.year, d.month, d.day)
        .difference(DateTime.utc(now.year, now.month, now.day))
        .inDays;
    if (left <= 0) return 'Sınavın bugün. Başarılar.';
    return 'Sınavına $left gün var. Günde $goal soruyla o güne kadar ${left * goal} soru çözersin.';
  }

  @override
  Widget build(BuildContext context) {
    final soft = context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant);
    return _PageBody(title: 'Çalışma planını kur', children: [
      const SizedBox(height: 10),
      Text('Sınavın ne zaman?', style: context.t.titleMedium),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () async {
              final d = await pickExamDate(context, date);
              if (d != null) onDate(d);
            },
            icon: const Icon(Icons.event_outlined),
            label: Text(date == null ? 'Tarih seç' : trDate(date!)),
          ),
        ),
        if (date != null)
          IconButton(
            tooltip: 'Tarihi kaldır',
            onPressed: () => onDate(null),
            icon: const Icon(Icons.close),
          ),
      ]),
      if (date == null) ...[
        const SizedBox(height: 6),
        Text('Belli değilse boş bırak.', style: soft),
      ],
      const SizedBox(height: 24),
      Text('Günde kaç soru çözmek istersin?', style: context.t.titleMedium),
      const SizedBox(height: 8),
      GoalPicker(value: goal, onChanged: onGoal),
      const SizedBox(height: 16),
      Text(_plan, style: context.t.bodyLarge),
      const SizedBox(height: 24),
      Text(
          'Şerit bağımsız bir çalışma uygulamasıdır; Millî Eğitim Bakanlığı veya başka bir resmî kurumla bağlantısı yoktur.',
          style: soft),
    ]);
  }
}

class GoalPicker extends StatelessWidget {
  const GoalPicker({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 15, label: Text('15')),
            ButtonSegment(value: 30, label: Text('30')),
            ButtonSegment(value: 50, label: Text('50')),
            ButtonSegment(value: 100, label: Text('100')),
          ],
          selected: {value},
          showSelectedIcon: false,
          onSelectionChanged: (v) => onChanged(v.first),
        ),
      );
}

Future<DateTime?> pickExamDate(BuildContext context, DateTime? current) {
  final now = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: current != null && !current.isBefore(DateTime(now.year, now.month, now.day))
        ? current
        : now.add(const Duration(days: 14)),
    firstDate: now,
    lastDate: DateTime(now.year + 2, now.month, now.day),
    helpText: 'Sınav tarihi',
  );
}
