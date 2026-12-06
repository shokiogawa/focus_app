import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/ads/data/admob.dart';

void main() {
  const banner = 'ca-app-pub-123/456';
  const interstitial = 'ca-app-pub-123/789';

  AdMobUnits? units(
    TargetPlatform platform, {
    bool release = true,
    bool production = false,
    String bannerId = banner,
    String interstitialId = interstitial,
  }) => AdMobUnits.forPlatform(
    platform,
    release: release,
    production: production,
    banner: bannerId,
    interstitial: interstitialId,
  );

  test('Firebase release builds and development use Google sample units', () {
    final android = units(TargetPlatform.android)!;
    expect(android.banner, 'ca-app-pub-3940256099942544/6300978111');
    expect(android.interstitial, 'ca-app-pub-3940256099942544/1033173712');
    final ios = units(TargetPlatform.iOS, release: false, production: true)!;
    expect(ios.banner, 'ca-app-pub-3940256099942544/2934735716');
    expect(ios.interstitial, 'ca-app-pub-3940256099942544/4411468910');
  });

  test('production requires both valid unit IDs on mobile', () {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      expect(units(platform, production: true)?.banner, banner);
      expect(units(platform, production: true)?.interstitial, interstitial);
      expect(units(platform, production: true, bannerId: ''), isNull);
      expect(units(platform, production: true, bannerId: interstitial), isNull);
    }
    expect(units(TargetPlatform.macOS), isNull);
  });
}
