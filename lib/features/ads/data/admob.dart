import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdMobUnits {
  const AdMobUnits(this.banner, this.interstitial);

  final String banner;
  final String interstitial;

  static AdMobUnits? forPlatform(
    TargetPlatform platform, {
    required bool release,
    required bool production,
    required String banner,
    required String interstitial,
  }) {
    if (platform != TargetPlatform.android && platform != TargetPlatform.iOS) {
      return null;
    }
    if (release && production) {
      final pattern = RegExp(r'^ca-app-pub-[0-9]+/[0-9]+$');
      if (!pattern.hasMatch(banner) ||
          !pattern.hasMatch(interstitial) ||
          banner == interstitial) {
        return null;
      }
      return AdMobUnits(banner, interstitial);
    }
    return platform == TargetPlatform.android
        ? const AdMobUnits(
          'ca-app-pub-3940256099942544/6300978111',
          'ca-app-pub-3940256099942544/1033173712',
        )
        : const AdMobUnits(
          'ca-app-pub-3940256099942544/2934735716',
          'ca-app-pub-3940256099942544/4411468910',
        );
  }

  static AdMobUnits? get current =>
      kIsWeb
          ? null
          : forPlatform(
            defaultTargetPlatform,
            release: kReleaseMode,
            production: const bool.fromEnvironment('ADMOB_PRODUCTION'),
            banner: const String.fromEnvironment('ADMOB_BANNER_ID'),
            interstitial: const String.fromEnvironment('ADMOB_INTERSTITIAL_ID'),
          );
}

class AdMob {
  final _consent = ConsentInformation.instance;

  Future<void> updateConsent() async {
    final result = Completer<void>();
    _consent.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      result.complete,
      (error) => result.completeError(error),
    );
    await result.future;
  }

  Future<void> showConsentIfRequired() async {
    await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
  }

  Future<void> showPrivacyOptions() async {
    await ConsentForm.showPrivacyOptionsForm((_) {});
  }

  Future<bool> get canRequestAds => _consent.canRequestAds();

  Future<bool> get privacyOptionsRequired async =>
      await _consent.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  Future<InterstitialAd?> loadInterstitial(String unit) async {
    final result = Completer<InterstitialAd?>();
    await InterstitialAd.load(
      adUnitId: unit,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: result.complete,
        onAdFailedToLoad: (_) => result.complete(null),
      ),
    );
    return result.future;
  }

  Future<void> showInterstitial(InterstitialAd ad) async {
    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) => closed.complete(),
      onAdFailedToShowFullScreenContent: (_, error) => closed.complete(),
    );
    try {
      await ad.show();
      await closed.future;
    } finally {
      await ad.dispose();
    }
  }
}
