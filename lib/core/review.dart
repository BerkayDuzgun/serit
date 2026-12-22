import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'review_stub.dart' if (dart.library.io) 'review_mobile.dart' as impl;

/// Google Play'in uygulama içi değerlendirme penceresi.
abstract class AppReview {
  static const _key = 'degerlendirme_istendi';

  /// Yalnızca geçilen bir denemenin ardından çağır. Kullanıcı başına en fazla bir kez istenir;
  /// pencerenin gerçekten görünüp görünmeyeceğine Google Play karar verir.
  static Future<void> afterPassedExam() async {
    if (!impl.supported) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_key) == true || !await impl.available()) return;
      await prefs.setBool(_key, true);
      await impl.request();
    } catch (e) {
      debugPrint('Değerlendirme açılamadı: $e');
    }
  }
}
