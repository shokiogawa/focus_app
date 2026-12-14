import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/home/application/scene_motion_cycle.dart';
import 'package:focus_app/features/summer_map/domain/scene.dart';

void main() {
  test('a video must match the screen orientation', () {
    expect(canPlaySceneVideo(width: 1920, height: 1080, portrait: true), isFalse);
    expect(canPlaySceneVideo(width: 1920, height: 1080, portrait: false), isTrue);
    expect(canPlaySceneVideo(width: 1080, height: 1920, portrait: true), isTrue);
    expect(canPlaySceneVideo(width: 1080, height: 1920, portrait: false), isFalse);
    expect(canPlaySceneVideo(width: 0, height: 1920, portrait: true), isFalse);
    expect(canPlaySceneVideo(width: 1080, height: 1080, portrait: true), isFalse);
  });

  test('only enabled foreground portrait scenes play immediately', () {
    for (var flags = 0; flags < 8; flags++) {
      expect(
        shouldPlaySceneLoop(
          enabled: (flags & 1) != 0,
          foreground: (flags & 2) != 0,
          portrait: (flags & 4) != 0,
        ),
        flags == 7,
      );
    }
  });

  test('each scene has its own bundled loop outside Drive sync targets', () {
    final paths = scenes.map((scene) => scene.loopAsset).toSet();
    expect(paths, hasLength(scenes.length));
    for (final scene in scenes) {
      final name = scene.imageAsset.split('/').last.split('.').first;
      expect(scene.loopAsset, 'assets/videos/loops/$name.mp4');
      expect(File(scene.loopAsset).lengthSync(), greaterThan(0));
    }
  });
}
