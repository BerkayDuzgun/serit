import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'haptics.dart';
import 'speech.dart';
import 'store.dart';

/// Doğrulanmış, geri yüklenmeye hazır yedek.
class BackupData {
  BackupData._(this._state, this._extra, this.date, this.questions, this.exams);
  final Map<String, dynamic> _state, _extra;
  final DateTime date;
  final int questions, exams;
}

/// Çalışma verisini metin olarak dışa aktarır ve geri yükler.
abstract class Backup {
  /// Cihaza ait kalan alanlar: reklam durumu ve tanıtım ekranı yedeğe girmez.
  static const _local = {'fin', 'lastAd', 'adFree', 'adDays', 'adQ', 'onb'};

  /// Her geri yüklemede artar; uygulama kökü bunu dinleyip yeniden kurulur.
  static final restored = ValueNotifier(0);

  static Future<String> export() async {
    await AppStore.I.flush();
    final prefs = await SharedPreferences.getInstance();
    final state = jsonDecode(prefs.getString('state')!) as Map<String, dynamic>;
    state.removeWhere((k, _) => _local.contains(k));
    await Future.wait([Haptics.load(), Speech.load()]);
    return jsonEncode({
      'serit': 1,
      'tarih': DateTime.now().millisecondsSinceEpoch,
      'veri': state,
      'ek': {
        'titresim': Haptics.enabled,
        'hiz': Speech.rate,
        'direksiyon': prefs.getStringList(drivingListKey) ?? const <String>[],
      },
    });
  }

  /// Metin geçerli bir Şerit yedeği değilse [FormatException] atar. Kayda dokunmaz.
  static BackupData parse(String text) {
    try {
      // Mesajlaşma uygulamaları başa veya sona yazı ekleyebilir.
      final j = jsonDecode(text.substring(text.indexOf('{'), text.lastIndexOf('}') + 1)) as Map<String, dynamic>;
      if (j['serit'] != 1) throw const FormatException();
      final s = j['veri'] as Map<String, dynamic>;
      void check(bool ok) {
        if (!ok) throw const FormatException();
      }

      final stats = [for (final v in (s['stats'] as Map).values) QStat.fromJson(v as List)];
      for (final q in stats) {
        check(q.seen >= 0 && q.correct >= 0 && q.correct <= q.seen && q.box >= -1);
      }
      final exams = [for (final e in s['exams'] as List) ExamRecord.fromJson(e as Map<String, dynamic>)];
      for (final e in exams) {
        check(e.correct >= 0 && e.wrong >= 0 && e.blank >= 0 && e.seconds >= 0);
      }
      for (final k in ['fav', 'read', 'known']) {
        check((s[k] as List).every((v) => v is String));
      }
      check((s['days'] as Map).values.every((v) => v is int && v >= 0));
      // Eski yedeklerde konu testi sonuçları yoktur.
      check((s['tests'] as Map? ?? const {}).values.every((v) => v is int && v >= 0 && v <= 10));
      check(((s['rush'] ?? 0) as int) >= 0);
      check((s['badges'] as List? ?? const []).every((v) => v is String));
      check((s['goal'] as int) > 0);
      final scale = s['scale'] as num;
      check(scale >= .9 && scale <= 1.4);
      final x = j['ek'] as Map<String, dynamic>? ?? const {};
      check(x['titresim'] is bool?);
      check(x['hiz'] == null || Speech.rates.containsKey((x['hiz'] as num).toDouble()));
      check((x['direksiyon'] as List? ?? const []).every((v) => v is String));
      return BackupData._(s, x, DateTime.fromMillisecondsSinceEpoch(j['tarih'] as int),
          stats.where((q) => q.seen > 0).length, exams.length);
    } catch (_) {
      throw const FormatException('Geçerli bir Şerit yedeği değil');
    }
  }

  /// Mevcut kaydın yerine yedeği koyar. Yeni kayıt okunamazsa eskisi aynen geri gelir.
  static Future<void> restore(BackupData b) async {
    final old = AppStore.I;
    await old.flush();
    final prefs = await SharedPreferences.getInstance();
    final before = prefs.getString('state')!;
    final current = jsonDecode(before) as Map<String, dynamic>;
    final next = jsonEncode({
      for (final e in current.entries)
        e.key: !_local.contains(e.key) && b._state.containsKey(e.key) ? b._state[e.key] : e.value,
      // Eski yedekte bu alanlar yoktur; cihazdaki sonuçlar yedeğinkilerle karışmasın.
      'tests': b._state['tests'] ?? const <String, int>{},
      'rush': b._state['rush'] ?? 0,
      'badges': b._state['badges'] ?? const <String>[],
    });
    // AppStore okuyamadığı kaydı 'state_bozuk' anahtarına kopyalar; sınama için boşaltılıp geri konur.
    final brokenBefore = prefs.getString('state_bozuk');
    await prefs.remove('state_bozuk');
    await prefs.setString('state', next);
    final store = AppStore(prefs, old.bank, clock: old.now);
    final failed = prefs.getString('state_bozuk') != null;
    if (failed) {
      await prefs.setString('state', before);
      await prefs.remove('state_bozuk');
    }
    if (brokenBefore != null) await prefs.setString('state_bozuk', brokenBefore);
    if (failed) throw const FormatException('Yedek okunamadı');
    final x = b._extra;
    if (x['titresim'] case final bool on) await Haptics.setEnabled(on);
    if (x['hiz'] case final num rate) await Speech.setRate(rate.toDouble());
    await prefs.setStringList(drivingListKey, List<String>.from(x['direksiyon'] ?? const []));
    AppStore.I = store;
    restored.value++;
  }
}
