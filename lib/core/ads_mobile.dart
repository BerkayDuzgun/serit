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

String _id(String real, String testAndroid, String testIos) =>
    real.isNotEmpty && !kDebugMode ? real : (Platform.isIOS ? testIos : testAndroid);

String get _bannerId =>
    _id(_banner, 'ca-app-pub-3940256099942544/6300978111', 'ca-app-pub-3940256099942544/2934735716');
String get _interstitialId =>
    _id(_interstitial, 'ca-app-pub-3940256099942544/1033173712', 'ca-app-pub-3940256099942544/4411468910');
String get _rewardedId =>
    _id(_rewarded, 'ca-app-pub-3940256099942544/5224354917', 'ca-app-pub-3940256099942544/1712485313');

bool get supported =>
    (Platform.isAndroid || Platform.isIOS) && !Platform.environment.containsKey('FLUTTER_TEST');

/// Onay alınıp reklam SDK'sı hazır olunca true olur.
final ready = ValueNotifier(false);
InterstitialAd? _loaded;

bool _starting = false;

/// Onay bilgisini günceller, gerekirse formu gösterir ve SDK'yı açar. İnternet yoksa sessizce
/// çıkar; hazır olana kadar yeniden çağrılabilir. Form yalnızca [canShow] izin verirken açılır.
Future<void> init(bool Function() canShow) async {
  if (ready.value || _starting) return;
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

void _loadInterstitial() {
  InterstitialAd.load(
    adUnitId: _interstitialId,
    request: const AdRequest(),
    adLoadCallback: InterstitialAdLoadCallback(
      onAdLoaded: (ad) => _loaded = ad,
      onAdFailedToLoad: (_) => _loaded = null,
    ),
  );
}

Future<bool> showInterstitial() async {
  if (!ready.value) return false;
  final ad = _loaded;
  _loaded = null;
  if (ad == null) {
    _loadInterstitial();
    return false;
  }
  if (!_foreground) {
    _loaded = ad;
    return false;
  }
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
    valueListenable: ready, builder: (_, ok, _) => ok ? _Banner(large) : const SizedBox.shrink());

class _Banner extends StatefulWidget {
  const _Banner(this.large);
  final bool large;
  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> {
  BannerAd? ad;
  bool loaded = false;
  Timer? retry;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    ad = BannerAd(
      adUnitId: _bannerId,
      size: widget.large ? AdSize.mediumRectangle : AdSize.banner,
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
          });
          retry = Timer(const Duration(minutes: 2), _load);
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
      : const SizedBox.shrink();
}
