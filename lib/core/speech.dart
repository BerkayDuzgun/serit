import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'speech_stub.dart' if (dart.library.io) 'speech_mobile.dart' as impl;

enum SpeechResult { ok, noTurkishVoice, failed }

/// Cihazın kendi sesiyle Türkçe okuma. Aynı anda tek metin okunur; yeni okuma öncekini susturur.
abstract class Speech {
  static const _key = 'okuma_hizi';

  /// Ayarlardaki hız seçenekleri; 1 olağan hızdır.
  static final rates = {.75: 'Yavaş', 1.0: 'Normal', 1.3: 'Hızlı'};

  static bool get supported => impl.supported;

  /// Şu an okuyan düğme; okuma yoksa null.
  static final speaking = ValueNotifier<Object?>(null);

  static double rate = 1;
  static Future<void>? _loaded;
  static int _run = 0;

  /// Kayıtlı hızı bir kez okur. Çağrılmasa da ilk okumadan önce kendiliğinden okunur.
  static Future<void> load() => _loaded ??= _read();

  static Future<void> _read() async {
    try {
      final r = (await SharedPreferences.getInstance()).getDouble(_key);
      if (rates.containsKey(r)) rate = r!;
    } catch (e) {
      debugPrint('Okuma hızı okunamadı: $e');
    }
  }

  static Future<void> setRate(double r) async {
    await load();
    rate = r;
    await (await SharedPreferences.getInstance()).setDouble(_key, r);
  }

  /// [text] metnini okur. [owner] okumayı başlatan düğmedir; [stop] yalnızca onu susturabilir.
  static Future<SpeechResult> speak(String text, Object owner) async {
    if (!supported) return SpeechResult.failed;
    final run = ++_run;
    speaking.value = owner;
    var result = SpeechResult.ok;
    try {
      await load();
      final ready = await _prepare().timeout(const Duration(seconds: 8));
      if (!ready) result = SpeechResult.noTurkishVoice;
      if (ready) {
        for (final part in speechParts(text)) {
          if (run != _run) break;
          if (!await impl.say(part)) {
            result = SpeechResult.failed;
            break;
          }
        }
      }
    } catch (e) {
      debugPrint('Metin okunamadı: $e');
      result = SpeechResult.failed;
    }
    // Araya yeni okuma girdiyse veya kullanıcı durdurduysa söylenecek bir şey yok.
    if (run != _run) return SpeechResult.ok;
    speaking.value = null;
    return result;
  }

  static Future<bool> _prepare() async {
    await impl.stop();
    return impl.prepare(rate);
  }

  /// Okumayı susturur. [owner] verilirse yalnızca onun başlattığı okuma durur.
  static Future<void> stop([Object? owner]) async {
    if (!supported || speaking.value == null || (owner != null && speaking.value != owner)) return;
    _run++;
    speaking.value = null;
    try {
      await impl.stop();
    } catch (e) {
      debugPrint('Okuma durdurulamadı: $e');
    }
  }
}

/// Android tek seferde en çok 4000 karakter okur; uzun metin satır veya cümle sonundan bölünür.
List<String> speechParts(String text, {int max = 3000}) {
  final out = <String>[];
  var rest = text.trim();
  while (rest.length > max) {
    final head = rest.substring(0, max);
    var cut = head.lastIndexOf('\n');
    if (cut <= 0) cut = head.lastIndexOf('. ') + 1;
    if (cut <= 0) cut = head.lastIndexOf(' ');
    if (cut <= 0) cut = max;
    out.add(rest.substring(0, cut).trim());
    rest = rest.substring(cut).trim();
  }
  if (rest.isNotEmpty) out.add(rest);
  return out;
}
