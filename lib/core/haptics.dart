import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Dokunma titreşimleri. Ayarlardan kapatılabilir; varsayılan açıktır.
abstract class Haptics {
  static const _key = 'titresim';
  static bool enabled = true;
  static Future<void>? _loaded;

  /// Kayıtlı ayarı bir kez okur. Çağrılmasa da ilk titreşimden önce kendiliğinden okunur.
  static Future<void> load() => _loaded ??= _read();

  static Future<void> _read() async {
    try {
      enabled = (await SharedPreferences.getInstance()).getBool(_key) ?? true;
    } catch (e) {
      debugPrint('Titreşim ayarı okunamadı: $e');
    }
  }

  static Future<void> setEnabled(bool on) async {
    await load();
    enabled = on;
    await (await SharedPreferences.getInstance()).setBool(_key, on);
  }

  /// Şık seçme, düğme gibi küçük dokunuşlar.
  static void light() => _play(HapticFeedback.selectionClick);

  /// Doğru cevap, tamamlanan hedef.
  static void success() => _play(HapticFeedback.mediumImpact);

  /// Yanlış cevap.
  static void error() => _play(HapticFeedback.heavyImpact);

  static Future<void> _play(Future<void> Function() effect) async {
    await load();
    if (!enabled) return;
    try {
      await effect();
    } catch (e) {
      debugPrint('Titreşim çalışmadı: $e');
    }
  }
}
