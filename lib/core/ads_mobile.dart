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

Future<void> init() async {
  final done = Completer<void>();
  void finish() {
    if (!done.isCompleted) done.complete();
  }

  ConsentInformation.instance.requestConsentInfoUpdate(
    ConsentRequestParameters(),
    () async {
      await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
      finish();
    },
    (_) => finish(),
  );
  await done.future;
  if (!await ConsentInformation.instance.canRequestAds()) return;
  await MobileAds.instance
      .updateRequestConfiguration(RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg));
  await MobileAds.instance.initialize();
  ready.value = true;
  _loadInterstitial();
}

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
  final done = Completer<bool>();
  ad.fullScreenContentCallback = FullScreenContentCallback(
    onAdDismissedFullScreenContent: (ad) {
      ad.dispose();
      _loadInterstitial();
      done.complete(true);
    },
    onAdFailedToShowFullScreenContent: (ad, _) {
      ad.dispose();
      _loadInterstitial();
      done.complete(false);
    },
  );
  await ad.show();
  return done.future;
}

Future<bool> showRewarded() async {
  if (!ready.value) return false;
  final done = Completer<bool>();
  await RewardedAd.load(
    adUnitId: _rewardedId,
    request: const AdRequest(),
    rewardedAdLoadCallback: RewardedAdLoadCallback(
      onAdFailedToLoad: (_) => done.complete(false),
      onAdLoaded: (ad) {
        var earned = false;
        ad.fullScreenContentCallback = FullScreenContentCallback(
          onAdDismissedFullScreenContent: (ad) {
            ad.dispose();
            done.complete(earned);
          },
          onAdFailedToShowFullScreenContent: (ad, _) {
            ad.dispose();
            done.complete(false);
          },
        );
        ad.show(onUserEarnedReward: (_, _) => earned = true);
      },
    ),
  );
  return done.future.timeout(const Duration(minutes: 3), onTimeout: () => false);
}

Future<bool> privacyOptionsRequired() async =>
    await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
    PrivacyOptionsRequirementStatus.required;

Future<void> showPrivacyOptions() => ConsentForm.showPrivacyOptionsForm((_) {});

Widget banner() => ValueListenableBuilder(
    valueListenable: ready, builder: (_, ok, _) => ok ? const _Banner() : const SizedBox.shrink());

class _Banner extends StatefulWidget {
  const _Banner();
  @override
  State<_Banner> createState() => _BannerState();
}

class _BannerState extends State<_Banner> {
  BannerAd? ad;
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    ad = BannerAd(
      adUnitId: _bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => loaded = true);
        },
        onAdFailedToLoad: (a, _) {
          a.dispose();
          ad = null;
        },
      ),
    )..load();
  }

  @override
  void dispose() {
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
