import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../core/providers/preferences_provider.dart';
import '../data/admob.dart';
import '../domain/interstitial_policy.dart';

typedef AdsState = ({String? bannerId, bool privacyOptionsRequired});

final adsProvider = NotifierProvider<AdsController, AdsState>(
  AdsController.new,
);
final adMobProvider = Provider<AdMob>((ref) => AdMob());

class AdsController extends Notifier<AdsState> {
  static const _cooldownKey = 'admob_last_interstitial_attempt_ms';
  final _policy = InterstitialPolicy();
  InterstitialAd? _interstitial;
  bool _consentBusy = false;
  bool _consentChecked = false;
  bool _loading = false;
  bool _showing = false;
  bool _disposed = false;
  int _consentVersion = 0;

  AdMob get _sdk => ref.read(adMobProvider);

  @override
  AdsState build() {
    ref.onDispose(() {
      _disposed = true;
      _discardInterstitial();
    });
    return (bannerId: null, privacyOptionsRequired: false);
  }

  void _discardInterstitial() {
    final ad = _interstitial;
    _interstitial = null;
    if (ad != null) unawaited(ad.dispose());
  }

  Future<void> prepare(bool Function() canPresent) async {
    final units = AdMobUnits.current;
    if (units == null || _consentBusy || !canPresent()) return;
    if (_consentChecked) {
      if (state.bannerId != null) unawaited(_preload(units.interstitial));
      return;
    }
    _consentBusy = true;
    try {
      try {
        await _sdk.updateConsent();
        if (_disposed || !canPresent()) return;
        await _sdk.showConsentIfRequired();
      } catch (_) {
        // UMP can still authorize ads from a previous session.
      }
      if (_disposed) return;
      await _updateAvailability(units);
      _consentChecked = true;
    } catch (_) {
      // Ads remain unavailable when the SDK cannot confirm eligibility.
    } finally {
      _consentBusy = false;
    }
  }

  Future<bool> openPrivacyOptions(bool Function() canPresent) async {
    final units = AdMobUnits.current;
    if (units == null || _consentBusy || _showing || !canPresent()) {
      return false;
    }
    _consentBusy = true;
    _consentVersion++;
    _discardInterstitial();
    state = (bannerId: null, privacyOptionsRequired: true);
    try {
      await _sdk.showPrivacyOptions();
      if (!_disposed) await _updateAvailability(units);
    } catch (_) {
      if (!_disposed) {
        state = (bannerId: null, privacyOptionsRequired: true);
      }
    } finally {
      _consentBusy = false;
    }
    return true;
  }

  Future<void> _updateAvailability(AdMobUnits units) async {
    final privacy = await _sdk.privacyOptionsRequired;
    if (_disposed) return;
    state = (bannerId: null, privacyOptionsRequired: privacy);
    if (!await _sdk.canRequestAds || _disposed) return;
    await _sdk.initialize();
    if (_disposed) return;
    state = (bannerId: units.banner, privacyOptionsRequired: privacy);
    unawaited(_preload(units.interstitial));
  }

  Future<void> _preload(String unit) async {
    if (_loading || _showing || _interstitial != null || _disposed) return;
    _loading = true;
    final version = _consentVersion;
    try {
      final ad = await _sdk.loadInterstitial(unit);
      if (_disposed || version != _consentVersion) {
        await ad?.dispose();
      } else {
        _interstitial = ad;
      }
    } catch (_) {
      // A later eligible screen or completion can retry the load.
    } finally {
      _loading = false;
    }
  }

  Future<void> onTimerChanged({
    required bool wasRunning,
    required bool running,
    required bool wasResting,
    required bool resting,
    required bool naturallyCompleted,
    required bool Function() canPresent,
  }) async {
    final completed = _policy.onTimerChanged(
      wasRunning: wasRunning,
      running: running,
      wasResting: wasResting,
      resting: resting,
      naturallyCompleted: naturallyCompleted,
      foreground: canPresent(),
    );
    final units = AdMobUnits.current;
    if (!completed || units == null || _consentBusy || _showing) return;
    final ad = _interstitial;
    if (ad == null) {
      unawaited(prepare(canPresent));
      return;
    }

    final prefs = ref.read(preferencesProvider);
    final milliseconds = prefs.getInt(_cooldownKey);
    final lastAttempt =
        milliseconds == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(milliseconds);
    final now = DateTime.now();
    if (!_policy.canShow(now, lastAttempt) || !canPresent()) return;

    _interstitial = null;
    _showing = true;
    final version = _consentVersion;
    var handedToSdk = false;
    try {
      if (!await prefs.setInt(_cooldownKey, now.millisecondsSinceEpoch) ||
          _disposed ||
          _consentBusy ||
          version != _consentVersion ||
          state.bannerId == null ||
          !canPresent()) {
        return;
      }
      _policy.markAttempt();
      handedToSdk = true;
      await _sdk.showInterstitial(ad);
    } catch (_) {
      // An ad failure must not interrupt the completed focus session.
    } finally {
      if (!handedToSdk) unawaited(ad.dispose());
      _showing = false;
      if (!_disposed && state.bannerId != null) {
        unawaited(_preload(units.interstitial));
      }
    }
  }
}
