import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/ads.dart';
import '../core/store.dart';
import '../data/guide_text.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/lesson_body.dart';

/// Direksiyon (uygulama) sınavı rehberi.
class DrivingScreen extends StatelessWidget {
  const DrivingScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Direksiyon sınavı')),
        bottomNavigationBar: const AdBar(),
        body: SafeArea(
          child: PageWidth(
            child: FutureBuilder(
              future: drivingGuide,
              builder: (context, snap) {
                if (snap.hasError) return const Center(child: Text('Rehber açılamadı.'));
                final sections = snap.data ?? const <DrivingSection>[];
                if (sections.isEmpty) return const SizedBox.shrink();
                return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
                  Text('Teorik sınavdan sonraki adım. B sınıfı otomobil sınavına göre anlatılır.',
                      style: context.t.bodyLarge),
                  const SizedBox(height: 14),
                  Panel(
                    padding: EdgeInsets.zero,
                    child: Column(children: [
                      for (final (i, s) in sections.indexed) ...[
                        if (i > 0) const Divider(indent: 16),
                        ListTile(
                          onTap: () => push(context, _SectionScreen(s)),
                          title: Text(s.title, style: context.t.titleMedium),
                          subtitle: Text(s.summary),
                          trailing: Icon(s.checks.isEmpty ? Icons.chevron_right : Icons.checklist),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        ),
                      ],
                    ]),
                  ),
                  const SizedBox(height: 20),
                  Text(
                      'Kaynak: MEB Özel Motorlu Taşıt Sürücüleri Kursu Yönetmeliği ve ekindeki değerlendirme formu '
                      '(9 Temmuz 2024 değişikliğiyle). Kurallar değişebilir; sınavdan önce kursuna sor.',
                      style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant)),
                ]);
              },
            ),
          ),
        ),
      );
}

class _SectionScreen extends StatelessWidget {
  const _SectionScreen(this.s);
  final DrivingSection s;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Direksiyon sınavı')),
        body: SafeArea(
          child: PageWidth(
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
              Text(s.title, style: context.t.headlineMedium),
              if (s.checks.isNotEmpty) _Checklist(s.checks),
              LessonBody(blocks: s.blocks, visuals: s.visuals),
            ]),
          ),
        ),
      );
}

/// İşaretler cihazda saklanır.
class _Checklist extends StatefulWidget {
  const _Checklist(this.items);
  final List<(String, String, String)> items;

  @override
  State<_Checklist> createState() => _ChecklistState();
}

class _ChecklistState extends State<_Checklist> {
  static const _key = drivingListKey;
  Set<String> _done = {};
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _done = {...?prefs.getStringList(_key)};
      _ready = true;
    });
  }

  Future<void> _set(Set<String> v) async {
    setState(() => _done = v);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, v.toList());
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final done = items.where((i) => _done.contains(i.$2)).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 12),
      Text('$done / ${items.length} hazır', style: context.t.bodyLarge),
      const SizedBox(height: 8),
      Bar(done / items.length),
      for (final h in {for (final i in items) i.$1}) ...[
        if (h.isNotEmpty)
          Padding(
              padding: const EdgeInsets.only(top: 22, bottom: 8),
              child: Semantics(header: true, child: Text(h, style: context.t.titleLarge))),
        Panel(
          padding: EdgeInsets.zero,
          child: Column(children: [
            for (final (_, id, text) in items.where((i) => i.$1 == h))
              CheckboxListTile(
                value: _done.contains(id),
                onChanged: _ready
                    ? (v) => _set(v == true ? {..._done, id} : _done.where((d) => d != id).toSet())
                    : null,
                title: Text(text, style: context.t.bodyLarge),
                controlAffinity: ListTileControlAffinity.leading,
              ),
          ]),
        ),
      ],
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
            onPressed: _ready && done > 0 ? () => _set({}) : null, child: const Text('İşaretleri temizle')),
      ),
    ]);
  }
}
