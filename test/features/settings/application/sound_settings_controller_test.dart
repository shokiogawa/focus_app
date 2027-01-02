import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/core/providers/preferences_provider.dart';
import 'package:focus_app/features/settings/application/sound_settings_controller.dart';
import '../../../support/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('default sound and motion preferences', () async {
    final c = await testContainer();
    expect(c.read(soundSettingsProvider), (bgm: .35, ambient: .8, motion: true, autoPlay: true));
  });
  test('settings restore from preferences', () async {
    final c = await testContainer({'bgm': .1, 'ambient': .2, 'motion': false});
    expect(c.read(soundSettingsProvider), (bgm: .1, ambient: .2, motion: false, autoPlay: true));
  });
  test('each setting updates independently and persists', () async {
    final c = await testContainer();
    final controller = c.read(soundSettingsProvider.notifier);
    controller.setBgm(0);
    expect(c.read(soundSettingsProvider), (bgm: 0.0, ambient: .8, motion: true, autoPlay: true));
    controller.setAmbient(1);
    controller.setMotion(false);
    expect(c.read(soundSettingsProvider), (bgm: 0.0, ambient: 1.0, motion: false, autoPlay: true));
    final prefs = c.read(preferencesProvider);
    expect(prefs.getDouble('bgm'), 0.0);
    expect(prefs.getDouble('ambient'), 1.0);
    expect(prefs.getBool('motion'), isFalse);
    controller.setAutoPlay(false);
    expect(c.read(soundSettingsProvider).autoPlay, isFalse);
    expect(prefs.getBool('auto_play'), isFalse);
  });
}
