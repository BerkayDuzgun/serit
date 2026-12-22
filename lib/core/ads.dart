import 'package:material_ui/material_ui.dart';

import 'ad_policy.dart';
import 'ads_stub.dart' if (dart.library.io) 'ads_mobile.dart' as impl;
import 'store.dart';

/// Reklam katmanının dışa açık yüzü. Web'de ve reklamsız haktayken sessizce devre dışıdır.
abstract class Ads {
  static bool get supported => impl.supported;

  /// Hazır olana kadar yeniden çağrılabilir. [canShow] izin formunun açılabileceği anı bildirir.
  static Future<void> init(bool Function() canShow) async {
    if (supported) await impl.init(canShow);
  }

  /// Sonuç ekranından çıkarken çağrılır; kurallar uygunsa geçiş reklamı gösterir.
  static Future<void> afterSession(int questionCount) async {
    final s = AppStore.I;
    if (!supported) return;
    final ok = AdPolicy.canShowInterstitial(
      now: s.now(),
      finishedSessions: s.finishedSessions,
      lastSessionQuestions: questionCount,
      shownToday: s.interstitialsToday,
      lastShown: s.lastInterstitial,
      adFreeUntil: s.adFreeUntil,
    );
    if (ok && await impl.showInterstitial()) s.interstitialShown();
  }

  /// Ödüllü reklam; sonuna kadar izlenirse 24 saat reklamsız kullanım verir.
  static Future<bool> watchForAdFree(bool Function() canShow) async {
    if (!supported) return false;
    final ok = await impl.showRewarded(canShow);
    if (ok) AppStore.I.grantAdFree(AdPolicy.rewardAdFree);
    return ok;
  }

  static Future<bool> privacyOptionsRequired() async =>
      supported && await impl.privacyOptionsRequired();

  static Future<void> showPrivacyOptions() => impl.showPrivacyOptions();
}

/// Liste ve sonuç ekranlarının içine, kaydırılan içeriğin sonuna konan büyük reklam alanı.
/// Soru, sınav ve ders okuma ekranlarında KULLANILMAZ. Yüklenmezse hiç yer kaplamaz.
class InlineAd extends StatelessWidget {
  const InlineAd({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
      // Kutu 300 piksel genişliğindedir; dar ekranda kırpılmış reklam gösterilmez.
      builder: (_, box) =>
          box.maxWidth < 300 ? const SizedBox.shrink() : _whenAllowed(() => impl.banner(large: true)));
}

Widget _whenAllowed(Widget Function() ad) {
  if (!Ads.supported) return const SizedBox.shrink();
  return ListenableBuilder(
    listenable: AppStore.I,
    builder: (_, _) =>
        AppStore.I.adFree || AppStore.I.finishedSessions == 0 ? const SizedBox.shrink() : ad(),
  );
}

/// Liste ekranlarının altındaki küçük banner. Yüklenmezse hiç yer kaplamaz.
class BannerSlot extends StatelessWidget {
  const BannerSlot({super.key});

  @override
  Widget build(BuildContext context) => _whenAllowed(impl.banner);
}
