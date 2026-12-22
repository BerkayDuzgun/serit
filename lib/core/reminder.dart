import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'reminder_stub.dart' if (dart.library.io) 'reminder_mobile.dart' as impl;

/// Hatırlatmanın bir sonraki zamanı. Saat geçtiyse veya bugünkü hedef tamamsa yarına kalır.
DateTime nextReminder(DateTime now, TimeOfDay time, {required bool doneToday}) {
  final today = DateTime(now.year, now.month, now.day, time.hour, time.minute);
  return !doneToday && today.isAfter(now)
      ? today
      : DateTime(now.year, now.month, now.day + 1, time.hour, time.minute);
}

/// Kurulacak bildirimlerin zamanları. Uygulama her kullanımda bunları yeniler; [reminderDays] gün
/// hiç açılmazsa bildirimler kendiliğinden biter.
List<DateTime> reminderTimes(DateTime now, TimeOfDay time, {required bool doneToday}) {
  final f = nextReminder(now, time, doneToday: doneToday);
  return [for (var i = 0; i < reminderDays; i++) DateTime(f.year, f.month, f.day + i, f.hour, f.minute)];
}

const reminderDays = 14;

/// İsteğe bağlı günlük çalışma hatırlatması (yalnızca Android). Varsayılan kapalıdır.
abstract class Reminder {
  static const _key = 'hatirlatma'; // Gün başından dakika; yoksa kapalı.
  static const defaultTime = TimeOfDay(hour: 20, minute: 0);

  static bool get supported => impl.supported;

  /// Açık hatırlatmanın saati; kapalıysa null.
  static final time = ValueNotifier<TimeOfDay?>(null);

  /// Son seçilen saat. Bildirim izni sistemden kapatılıp açılsa da korunur.
  static Future<TimeOfDay?> savedTime() async {
    final m = (await SharedPreferences.getInstance()).getInt(_key);
    return m == null || m < 0 || m >= 24 * 60 ? null : TimeOfDay(hour: m ~/ 60, minute: m % 60);
  }

  /// Uygulama öne gelince çağrılır: yeni telefona taşınan veya saat dilimi değişen kayıt yeniden kurulur.
  static Future<void> start({required bool doneToday}) async {
    if (!supported) return;
    try {
      // İzin telefon ayarlarından kapatıldıysa hatırlatma açık görünmesin.
      final t = await savedTime();
      time.value = t != null && await impl.allowed() ? t : null;
      await refresh(doneToday: doneToday);
    } catch (e) {
      debugPrint('Hatırlatma kurulamadı: $e');
    }
  }

  /// Hedefin tamamlandığı gün bildirim gelmemesi için uygulamadan çıkarken çağrılır.
  static Future<void> refresh({required bool doneToday}) async {
    final t = time.value;
    if (!supported || t == null) return;
    try {
      await impl.schedule(reminderTimes(DateTime.now(), t, doneToday: doneToday));
    } catch (e) {
      debugPrint('Hatırlatma kurulamadı: $e');
    }
  }

  /// Gerekirse bildirim iznini ister. İzin verilmezse false döner.
  static Future<bool> enable(TimeOfDay t, {required bool doneToday}) async {
    if (!supported || !await impl.requestPermission()) return false;
    await impl.schedule(reminderTimes(DateTime.now(), t, doneToday: doneToday));
    await (await SharedPreferences.getInstance()).setInt(_key, t.hour * 60 + t.minute);
    time.value = t;
    return true;
  }

  static Future<void> disable() async {
    time.value = null;
    await (await SharedPreferences.getInstance()).remove(_key);
    await impl.cancel();
  }
}
