import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../core/ads.dart';
import '../core/backup.dart';
import '../core/haptics.dart';
import '../core/reminder.dart';
import '../core/speech.dart';
import '../core/store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/speak_button.dart';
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

  @override
  void initState() {
    super.initState();
    _loadSound();
  }

  Future<void> _loadSound() async {
    await Future.wait([Speech.load(), Haptics.load()]);
    if (mounted) setState(() {});
  }

  Future<void> _setRate(double rate) async {
    await Speech.stop();
    await Speech.setRate(rate);
    if (mounted) setState(() {});
  }

  Future<void> _setHaptics(bool on) async {
    await Haptics.setEnabled(on);
    Haptics.light();
    if (mounted) setState(() {});
  }

  String _storeUrl(PackageInfo p) => 'https://play.google.com/store/apps/details?id=${p.packageName}';

  Future<void> _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  void _say(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  bool get _goalReached => AppStore.I.solvedToday >= AppStore.I.dailyGoal;

  Future<void> _setReminder(TimeOfDay? time) async {
    try {
      if (time == null) return await Reminder.disable();
      if (!await Reminder.enable(time, doneToday: _goalReached)) {
        _say('Bildirim izni verilmedi. Hatırlatma için telefonunun ayarlarından Şerit bildirimlerine izin ver.');
      }
    } catch (_) {
      _say('Hatırlatma ayarlanamadı. Biraz sonra yeniden dene.');
    }
  }

  Future<void> _toggleReminder(bool on) async =>
      _setReminder(on ? await Reminder.savedTime() ?? Reminder.defaultTime : null);

  Future<void> _pickReminderTime(TimeOfDay current) async {
    final t = await showTimePicker(context: context, initialTime: current, helpText: 'Hatırlatma saati');
    if (t != null) await _setReminder(t);
  }

  Future<void> _share(String text) => _send(ShareParams(text: text));

  Future<void> _send(ShareParams params) async {
    try {
      await SharePlus.instance.share(params);
    } catch (_) {
      _say('Paylaşım açılamadı.');
    }
  }

  Future<void> _backup() async {
    final text = await Backup.export();
    if (!mounted) return;
    final share = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: const Text('Yedek al'),
        content: const Text(
            kIsWeb
            ? 'Cevapların, sınav sonuçların ve ayarların tek bir metne dönüşür. Metnin tamamını bir dosyaya veya nota kaydet.'
            : 'Cevapların, sınav sonuçların ve ayarların tek bir dosyaya yazılır. Dosyayı Drive\'a kaydet veya kendine gönder.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Panoya kopyala')),
          if (!kIsWeb) FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Dosyayı paylaş')),
        ],
      ),
    );
    if (share == null) return;
    if (share) {
      final d = DateTime.now().toIso8601String().substring(0, 10);
      return _send(ShareParams(
        files: [XFile.fromData(utf8.encode(text), mimeType: 'text/plain')],
        fileNameOverrides: ['serit-yedek-$d.txt'],
      ));
    }
    try {
      await Clipboard.setData(ClipboardData(text: text));
      _say('Yedek panoya kopyalandı.');
    } catch (_) {
      _say('Yedek kopyalanamadı.');
    }
  }

  Future<void> _restore() async {
    final fromFile = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: const Text('Yedeği geri yükle'),
        content: const Text('Yedek dosyanı seç. Yedeği metin olarak kopyaladıysan panodan da alabilirsin.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Panodan al')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Dosya seç')),
        ],
      ),
    );
    if (fromFile == null) return;
    final BackupData b;
    try {
      final String text;
      if (fromFile) {
        // Bazı uygulamalar dosya türünü değiştirdiği için tür süzgeci yok; içerik zaten denetleniyor.
        final file = await openFile();
        if (file == null) return;
        if (await file.length() > 5 << 20) throw const FormatException();
        text = await file.readAsString();
      } else {
        text = (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
      }
      b = Backup.parse(text);
    } catch (_) {
      return _say(fromFile
          ? 'Bu dosya geçerli bir Şerit yedeği değil.'
          : 'Panoda geçerli bir yedek yok. Yedek metninin tamamını kopyalayıp yeniden dene.');
    }
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: const Text('Yedek geri yüklensin mi?'),
        content: Text('${trDate(b.date)} tarihli yedekte ${b.questions} çözülmüş soru ve ${b.exams} sınav sonucu var. '
            'Bu cihazdaki çalışma verilerinin yerine geçer. Geri alınamaz.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Geri yükle')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      // Başarılı olursa uygulama ana ekrandan yeniden açılır ve bilgi orada gösterilir.
      await Backup.restore(b);
    } catch (_) {
      _say('Yedek okunamadı. Mevcut kaydın değişmedi.');
    }
  }

  Future<void> _adFree() async {
    setState(() => loadingAd = true);
    final ok = await Ads.watchForAdFree(() => mounted && ModalRoute.of(context)!.isCurrent);
    if (!mounted) return;
    setState(() => loadingAd = false);
    _say(ok ? '24 saat boyunca reklam görmeyeceksin.' : 'Şu an reklam yüklenemedi. Biraz sonra yeniden dene.');
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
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
    _say('Çalışma verileri silindi.');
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
              if (Reminder.supported) ...[
                const SizedBox(height: 10),
                Panel(
                  padding: EdgeInsets.zero,
                  child: ValueListenableBuilder(
                    valueListenable: Reminder.time,
                    builder: (context, time, _) => Column(children: [
                      SwitchListTile(
                        title: const Text('Günlük hatırlatma'),
                        subtitle: const Text('Hedefini tamamladığın gün gelmez'),
                        value: time != null,
                        onChanged: (on) => _toggleReminder(on),
                      ),
                      if (time != null) ...[
                        const Divider(),
                        ListTile(
                          title: const Text('Hatırlatma saati'),
                          trailing: Text(
                              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                              style: context.t.bodyLarge),
                          onTap: () => _pickReminderTime(time),
                        ),
                      ],
                    ]),
                  ),
                ),
              ],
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
              h(Speech.supported ? 'Ses ve titreşim' : 'Titreşim'),
              if (Speech.supported) ...[
                Panel(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Sesli okuma hızı', style: context.t.bodyLarge),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<double>(
                        segments: [
                          for (final e in Speech.rates.entries) ButtonSegment(value: e.key, label: Text(e.value)),
                        ],
                        selected: {Speech.rate},
                        showSelectedIcon: false,
                        onSelectionChanged: (v) => _setRate(v.first),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const SpeakButton(text: 'Kavşağa yaklaşırken yavaşla ve sağdan gelen araca yol ver.'),
                  ]),
                ),
                const SizedBox(height: 10),
              ],
              Panel(
                padding: EdgeInsets.zero,
                child: SwitchListTile(
                  title: const Text('Titreşim'),
                  subtitle: const Text('Şık seçerken ve cevap verince kısa titreşim'),
                  value: Haptics.enabled,
                  onChanged: _setHaptics,
                ),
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
              h('Çalışma verileri'),
              Panel(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  ListTile(
                      title: const Text('Yedek al'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _backup),
                  const Divider(),
                  ListTile(
                      title: const Text('Yedeği geri yükle'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _restore),
                  const Divider(),
                  ListTile(
                      title: Text('Çalışma verilerini sil', style: TextStyle(color: context.c.error)),
                      onTap: _reset),
                ]),
              ),
              h('Hakkında'),
              Panel(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) ...[
                    ListTile(
                        title: const Text('Uygulamayı puanla'),
                        trailing: const Icon(Icons.open_in_new, size: 19),
                        onTap: () async => _open(_storeUrl(await info))),
                    const Divider(),
                    ListTile(
                        title: const Text('Uygulamayı paylaş'),
                        trailing: const Icon(Icons.share_outlined, size: 19),
                        onTap: () async =>
                            _share('Şerit ile ehliyet sınavına ücretsiz çalışabilirsin: ${_storeUrl(await info)}')),
                    const Divider(),
                  ],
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
