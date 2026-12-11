import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/summer_map/domain/scene.dart';

void main() {
  test('each scene has a bundled ambient mix', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets();
    expect(scenes.map((scene) => scene.ambientAsset).toSet(), hasLength(9));
    for (final scene in scenes) {
      expect(assets, contains(scene.ambientAsset));
    }
    expect(assets, contains('assets/audio/bgm/dream_culture.mp3'));
    final veranda = scenes.singleWhere(
      (scene) => scene.imageAsset == 'assets/images/veranda.webp',
    );
    expect(veranda.preferredBgmAsset, 'assets/audio/bgm/somewhere_sunny.mp3');
    expect(assets, contains(veranda.preferredBgmAsset));
  });

  test('nine scenes use unique matching image and audio asset names', () {
    expect(scenes.length, 9);
    expect(scenes.map((s) => s.imageAsset).toSet().length, 9);
    for (final scene in scenes) {
      expect(scene.bgmAsset, scene.imageAsset.replaceFirst('assets/images/', 'assets/audio/bgm/').replaceFirst('.webp', '.mp3'));
    }
  });
}
