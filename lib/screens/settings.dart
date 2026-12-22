import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../core/ads.dart';
import '../core/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'onboarding.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final Future<bool> privacyOptions = Ads.privacyOptionsRequired();
  late final Future<PackageInfo> info = PackageInfo.fromPlatform();
  bool loadingAd = false;

  Future<void> _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  Future<void> _adFree() async {
    setState(() => loadingAd = true);
    final ok = await Ads.watchForAdFree();
    if (!mounted) return;
    setState(() => loadingAd = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? '24 saat boyunca reklam görmeyeceksin.' : 'Şu an reklam yüklenemedi. Biraz sonra yeniden dene.')));
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Çalışma verileri silinsin mi?'),
        content: const Text('Cevapların, yanlışların, favorilerin ve sınav sonuçların silinir. Geri alınamaz.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
          FilledButton(
              style: FilledButton.styleFrom(backgroundColor: c.c.error, foregroundColor: c.c.onError),
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Verileri sil')),
        ],
      ),
    );
    if (ok != true) return;
    await AppStore.I.resetProgress();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Çalışma verileri silindi.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.I;
    Widget h(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 4, 10), child: Text(t, style: context.t.titleLarge));
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: SafeArea(
        child: PageWidth(
          child: ListenableBuilder(
            listenable: s,
            builder: (context, _) => ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
              h('Çalışma'),
              Panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Günlük soru hedefi', style: context.t.bodyLarge),
                  const SizedBox(height: 10),
                  GoalPicker(value: s.dailyGoal, onChanged: (v) => s.update(() => s.dailyGoal = v)),
                  if (s.examDate != null) ...[
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(child: Text('Sınav tarihi: ${trDate(s.examDate!)}', style: context.t.bodyLarge)),
                      TextButton(
                          onPressed: () => s.update(() => s.examDate = null), child: const Text('Kaldır')),
                    ]),
                  ],
                ]),
              ),
              h('Görünüm'),
              Panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(value: ThemeMode.system, label: Text('Otomatik')),
                        ButtonSegment(value: ThemeMode.light, label: Text('Açık')),
                        ButtonSegment(value: ThemeMode.dark, label: Text('Koyu')),
                      ],
                      selected: {s.themeMode},
                      showSelectedIcon: false,
                      onSelectionChanged: (v) => s.update(() => s.themeMode = v.first),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Yazı boyutu', style: context.t.bodyLarge),
                  Slider(
                    value: s.textScale,
                    min: .9,
                    max: 1.4,
                    divisions: 5,
                    label: '%${(s.textScale * 100).round()}',
                    onChanged: (v) => s.update(() => s.textScale = v),
                  ),
                ]),
              ),
              if (Ads.supported) ...[
                h('Reklamlar'),
                Panel(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                        s.adFree
                            ? 'Reklamsız kullanım açık. Bitiş: ${trDate(s.adFreeUntil!)} ${s.adFreeUntil!.hour.toString().padLeft(2, '0')}:${s.adFreeUntil!.minute.toString().padLeft(2, '0')}'
                            : 'Şerit reklamla ücretsiz kalıyor. Soru çözerken reklam çıkmaz. İstersen bir reklam izleyip 24 saat hepsini kapatabilirsin.',
                        style: context.t.bodyLarge),
                    if (!s.adFree) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                              onPressed: loadingAd ? null : _adFree,
                              child: Text(loadingAd ? 'Reklam yükleniyor' : 'Reklam izle, 24 saat kapat'))),
                    ],
                    FutureBuilder(
                        future: privacyOptions,
                        builder: (_, v) => v.data == true
                            ? const TextButton(
                                onPressed: Ads.showPrivacyOptions, child: Text('Reklam izinlerini değiştir'))
                            : const SizedBox.shrink()),
                  ]),
                ),
              ],
              h('Hakkında'),
              Panel(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  ListTile(
                      title: const Text('Kaynak kodu'),
                      subtitle: const Text('Soru eklemek ve hata bildirmek herkese açık'),
                      trailing: const Icon(Icons.open_in_new, size: 19),
                      onTap: () => _open(repoUrl)),
                  const Divider(),
                  ListTile(
                      title: const Text('Gizlilik politikası'),
                      trailing: const Icon(Icons.open_in_new, size: 19),
                      onTap: () => _open(privacyUrl)),
                  const Divider(),
                  ListTile(
                      title: const Text('Lisanslar ve görsel kaynakları'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        final v = await info;
                        if (context.mounted) {
                          showLicensePage(context: context, applicationName: 'Şerit', applicationVersion: v.version);
                        }
                      }),
                  const Divider(),
                  ListTile(
                      title: Text('Çalışma verilerini sil', style: TextStyle(color: context.c.error)),
                      onTap: _reset),
                ]),
              ),
              const SizedBox(height: 18),
              FutureBuilder(
                  future: info,
                  builder: (_, v) => Text(
                      'Sürüm ${v.data?.version ?? ''}. Şerit bağımsız bir çalışma uygulamasıdır; Millî Eğitim Bakanlığı veya başka bir resmî kurumla bağlantısı yoktur. Sorular özgündür, gerçek sınav soruları değildir.',
                      style: context.t.bodyMedium!.copyWith(color: context.c.onSurfaceVariant))),
            ]),
          ),
        ),
      ),
    );
  }
}
