import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/speech.dart';

/// Metni sesli okur; okurken "Durdur"a döner. Ekrandan çıkınca, başka ekran açılınca, uygulama
/// arka plana geçince ve metin değişince susar. Desteklenmeyen yerde hiç yer kaplamaz.
class SpeakButton extends StatelessWidget {
  const SpeakButton({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Speech.supported ? _Button(text) : const SizedBox.shrink();
}

class _Button extends StatefulWidget {
  const _Button(this.text);
  final String text;
  @override
  State<_Button> createState() => _ButtonState();
}

class _ButtonState extends State<_Button> with AutomaticKeepAliveClientMixin {
  // Aynı metinli iki düğme karışmasın diye her düğmenin kendi kimliği var.
  final _owner = Object();
  late final AppLifecycleListener _lifecycle;

  /// Uzun derste metni izlemek için kaydırınca okuma kesilmesin.
  @override
  bool get wantKeepAlive => identical(Speech.speaking.value, _owner);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: () => Speech.stop(_owner));
    Speech.speaking.addListener(updateKeepAlive);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.of(context)?.isCurrent == false) _stopLater();
  }

  @override
  void didUpdateWidget(_Button old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _stopLater();
  }

  @override
  void dispose() {
    Speech.speaking.removeListener(updateKeepAlive);
    _lifecycle.dispose();
    _stopLater();
    super.dispose();
  }

  /// Çizim sürerken öteki düğmeler yenilenemez; durdurma çizimin ardına bırakılır.
  void _stopLater() => scheduleMicrotask(() => Speech.stop(_owner));

  Future<void> _toggle(bool on) async {
    if (on) return Speech.stop(_owner);
    final r = await Speech.speak(widget.text, _owner);
    if (!mounted || r == SpeechResult.ok) return;
    final noVoice = r == SpeechResult.noTurkishVoice;
    // Düğme açılır sayfalarda da kullanılıyor; alttaki bilgi çubuğu orada görünmezdi.
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: Text(noVoice ? 'Türkçe ses bulunamadı' : 'Metin okunamadı'),
        content: Text(noVoice
            ? 'Telefonunun ayarlarında "metin okuma" diye arayıp Türkçe sesi indirebilirsin. Sonra yeniden dene.'
            : 'Biraz sonra yeniden dene. Sorun sürerse telefonunun metin okuma ayarlarını kontrol et.'),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Tamam'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ValueListenableBuilder(
        valueListenable: Speech.speaking,
        builder: (_, who, _) {
          final on = identical(who, _owner);
          return TextButton.icon(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: () => _toggle(on),
            icon: Icon(on ? Icons.stop_circle_outlined : Icons.volume_up_outlined),
            label: Text(on ? 'Durdur' : 'Dinle'),
          );
        },
      );
  }
}
