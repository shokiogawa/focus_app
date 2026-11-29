import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/summer_map/domain/scene.dart';

void main() {
  test('nine scenes use unique matching image and audio asset names', () {
    expect(scenes.length, 9);
    expect(scenes.map((s) => s.imageAsset).toSet().length, 9);
    for (final scene in scenes) {
      expect(scene.bgmAsset, scene.imageAsset.replaceFirst('assets/images/', 'assets/audio/bgm/').replaceFirst('.webp', '.mp3'));
    }
  });
}
