import 'dart:async';
import 'dart:io';

import 'package:flutter_tts/flutter_tts.dart';

bool get supported => Platform.isAndroid && !Platform.environment.containsKey('FLUTTER_TEST');

FlutterTts? _tts;
Completer<bool>? _done;
bool _started = false;

FlutterTts get _engine {
  final ready = _tts;
  if (ready != null) return ready;
  final t = FlutterTts();
  t.setStartHandler(() => _started = true);
  // Durdurulan önceki okumanın geciken "bitti" bilgisi yeni okumayı bitirmesin.
  t.setCompletionHandler(() {
    if (_started) _finish(true);
  });
  t.setErrorHandler((_) => _finish(false));
  return _tts = t;
}

void _finish(bool ok) {
  final d = _done;
  _done = null;
  if (d != null && !d.isCompleted) d.complete(ok);
}

/// Türkçe sesi ve hızı ayarlar. Cihazda Türkçe ses yoksa false döner.
Future<bool> prepare(double rate) async {
  // Motor ilk açılışta bekleyen çağrılardan sonra dili cihazın diline çeviriyor. Bu çağrının
  // cevabı açılışın bittiğini gösterir; dil ancak ondan sonra ayarlanır.
  await _engine.awaitSpeakCompletion(false);
  if (await _engine.setLanguage('tr-TR') != 1) return false;
  await _engine.setSpeechRate(rate * .5); // Eklentide olağan hız 0,5'tir.
  return true;
}

/// Metni okur; bitince veya durdurulunca true, hata olursa false döner.
Future<bool> say(String text) async {
  final done = _done = Completer<bool>();
  _started = false;
  // Motor okumayı sessizce reddederse düğme "Durdur"da takılı kalmasın.
  final stuck = Timer(const Duration(seconds: 10), () {
    if (!_started && identical(_done, done)) _finish(false);
  });
  unawaited(_engine.speak(text, focus: true).catchError((Object _) => _finish(false)));
  final ok = await done.future;
  stuck.cancel();
  return ok;
}

Future<void> stop() async {
  _finish(true);
  // Hiç okuma yapılmadıysa ses motoru boşuna açılmasın.
  if (_tts != null) await _tts!.stop();
}
