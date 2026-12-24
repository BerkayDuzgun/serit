import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

/// Kimlikler derlemede --dart-define ile verilir. Verilmezse Google'ın resmî TEST
/// kimlikleri kullanılır; böylece depoyu klonlayan herkes güvenle çalıştırabilir.
const _banner = String.fromEnvironment('ADMOB_BANNER');
const _interstitial = String.fromEnvironment('ADMOB_INTERSTITIAL');
const _rewarded = String.fromEnvironment('ADMOB_REWARDED');

// Koşullar sabit olduğundan gerçek kimlikle yapılan yayın derlemesinde test kimlikleri pakete girmez.
const _realBanner = !kDebugMode && _banner != '';
const _realInterstitial = !kDebugMode && _interstitial != '';
const _realRewarded = !kDebugMode && _rewarded != '';

String get _bannerId {
  if (_realBanner) return _banner;
  return Platform.isIOS ? 'ca-app-pub-3940256099942544/2934735716' : 'ca-app-pub-3940256099942544/6300978111';
}

String get _interstitialId {
  if (_realInterstitial) return _interstitial;
  return Platform.isIOS ? 'ca-app-pub-3940256099942544/4411468910' : 'ca-app-pub-3940256099942544/1033173712';
}

String get _rewardedId {
  if (_realRewarded) return _rewarded;
  return Platform.isIOS ? 'ca-app-pub-3940256099942544/1712485313' : 'ca-app-pub-3940256099942544/5224354917';
}

bool get supported =>
    (Platform.isAndroid || Platform.isIOS) && !Platform.environment.containsKey('FLUTTER_TEST');

/// Onay alınıp reklam SDK'sı hazır olunca true olur.
final ready = ValueNotifier(false);
InterstitialAd? _loaded;
DateTime? _loadedAt;
bool _loading = false;

bool _starting = false;

/// Onay bilgisini günceller, gerekirse formu gösterir ve SDK'yı açar. İnternet yoksa sessizce
/// çıkar; hazır olana kadar yeniden çağrılabilir. Form yalnızca [canShow] izin verirken açılır.
Future<void> init(bool Function() canShow) async {
  if (ready.value) return _loadInterstitial();
  if (_starting) return;
  _starting = true;
  try {
    final info = ConsentInformation.instance;
    final updated = Completer<void>();
    info.requestConsentInfoUpdate(ConsentRequestParameters(), updated.complete, (_) => updated.complete());
    await updated.future;
    if (await info.getConsentStatus() == ConsentStatus.required) await _askConsent(canShow);
    if (!await info.canRequestAds()) return;
    await MobileAds.instance
        .updateRequestConfiguration(RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg));
    await MobileAds.instance.initialize();
    ready.value = true;
    _loadInterstitial();
  } catch (e) {
    debugPrint('Reklam hazırlanamadı: $e');
  } finally {
    _starting = false;
  }
}

Future<void> _askConsent(bool Function() canShow) {
  final closed = Completer<void>();
  ConsentForm.loadConsentForm((form) {
    // Form inerken kullanıcı soru ekranına geçtiyse sonraki uygun ana kalır.
    if (!canShow()) {
      form.dispose();
      return closed.complete();
    }
    form.show((_) => closed.complete());
  }, (_) => closed.complete());
  return closed.future;
}

bool get _foreground => WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

/// Elde taze reklam yoksa yenisini hazırlar. Yüklenen reklam bir saat sonra geçersizleşir.
void _loadInterstitial() {
  if (_loadedAt != null && DateTime.now().difference(_loadedAt!) > const Duration(minutes: 50)) {
    _loaded?.dispose();
    _loaded = null;
  }
  if (_loading || _loaded != null) return;
  _loading = true;
  InterstitialAd.load(
    adUnitId: _interstitialId,
    request: const AdRequest(),
    adLoadCallback: InterstitialAdLoadCallback(
      onAdLoaded: (ad) {
        _loading = false;
        _loaded = ad;
        _loadedAt = DateTime.now();
      },
      onAdFailedToLoad: (_) => _loading = false,
    ),
  );
}

Future<bool> showInterstitial() async {
  if (!ready.value) return false;
  _loadInterstitial();
  final ad = _loaded;
  if (ad == null || !_foreground) return false;
  _loaded = null;
  return _show(ad, (c) => ad.fullScreenContentCallback = c, ad.show).whenComplete(_loadInterstitial);
}

/// Tam ekran reklamı gösterir; kapanınca true döner. Açılamazsa çağıran ekran beklemede kalmaz.
Future<bool> _show<T extends Ad>(
    T ad, void Function(FullScreenContentCallback<T>) listen, Future<void> Function() show) async {
  final done = Completer<bool>();
  void finish(bool shown) {
    if (done.isCompleted) return;
    ad.dispose();
    done.complete(shown);
  }

  // Süre yalnızca açılış içindir; izleme süresi sınırlanmaz.
  final notOpened = Timer(const Duration(seconds: 8), () => finish(false));
  listen(FullScreenContentCallback(
    onAdShowedFullScreenContent: (_) => notOpened.cancel(),
    onAdDismissedFullScreenContent: (_) => finish(true),
    onAdFailedToShowFullScreenContent: (_, _) => finish(false),
  ));
  try {
    await show();
  } catch (e) {
    debugPrint('Reklam açılamadı: $e');
    finish(false);
  }
  return done.future.whenComplete(notOpened.cancel);
}

/// Kullanıcının isteğiyle açılan ödüllü reklam. Yüklenene kadar başka ekrana geçildiyse gösterilmez.
Future<bool> showRewarded(bool Function() canShow) async {
  await init(canShow);
  if (!ready.value) return false;
  final loading = Completer<RewardedAd?>();
  await RewardedAd.load(
    adUnitId: _rewardedId,
    request: const AdRequest(),
    rewardedAdLoadCallback: RewardedAdLoadCallback(
      onAdFailedToLoad: (_) {
        if (!loading.isCompleted) loading.complete(null);
      },
      onAdLoaded: (ad) => loading.isCompleted ? ad.dispose() : loading.complete(ad),
    ),
  );
  final ad = await loading.future.timeout(const Duration(seconds: 30), onTimeout: () {
    loading.complete(null);
    return null;
  });
  if (ad == null) return false;
  if (!canShow() || !_foreground) {
    await ad.dispose();
    return false;
  }
  var earned = false;
  await _show(ad, (c) => ad.fullScreenContentCallback = c, () => ad.show(onUserEarnedReward: (_, _) => earned = true));
  return earned;
}

Future<bool> privacyOptionsRequired() async =>
    await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
    PrivacyOptionsRequirementStatus.required;

Future<void> showPrivacyOptions() => ConsentForm.showPrivacyOptionsForm((_) {});

Widget banner({bool large = false}) => ValueListenableBuilder(
    valueListenable: ready, builder: (_, ok, _) => !ok
        ? const SizedBox.shrink()
        : large
            ? const _Banner(null)
            // Ekran dönünce genişlik değişir; anahtar sayesinde yeni ölçüde reklam yüklenir.
            : LayoutBuilder(builder: (_, box) {
                final w = box.maxWidth.truncate();
                return _Banner(w, key: ValueKey(w));
              }));

class _Banner extends StatefulWidget {
  const _Banner(this.width, {super.key});

  /// Boşsa 300x250 kutu, doluysa bu genişliğe uyan şerit.
  final int? width;
  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> {
  BannerAd? ad;
  bool loaded = false;
  Timer? retry;

  /// Şeridin yeri baştan ayrılır; reklam gelince liste kayıp parmağın altına reklam girmez.
  double reserved = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool reserve = true}) async {
    var size = AdSize.mediumRectangle;
    if (widget.width case final w?) {
      // Yerine önerilen "large" ölçü ekranı fazla kapladığı için bilerek kullanılmıyor.
      // ignore: deprecated_member_use
      size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(w) ?? AdSize.banner;
      if (!mounted) return;
      if (reserve) setState(() => reserved = size.height.toDouble());
    }
    ad = BannerAd(
      adUnitId: _bannerId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => loaded = true);
        },
        onAdFailedToLoad: (a, _) {
          a.dispose();
          if (!mounted) return;
          setState(() {
            ad = null;
            loaded = false;
            reserved = 0;
          });
          retry = Timer(const Duration(minutes: 2), () => _load(reserve: false));
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    retry?.cancel();
    ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => loaded && ad != null
      // Alt boşluk, gezinme çubuğuna dokunurken yanlışlıkla reklama basılmasını önler.
      ? Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 10),
          child: Center(
              heightFactor: 1,
              child: SizedBox(
                  width: ad!.size.width.toDouble(),
                  height: ad!.size.height.toDouble(),
                  child: AdWidget(ad: ad!))))
      : SizedBox(height: reserved == 0 ? 0 : reserved + 14);
}
