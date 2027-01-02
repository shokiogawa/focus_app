import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/preferences_provider.dart';

typedef SoundSettingsState = ({double bgm, double ambient, bool motion, bool autoPlay});
final soundSettingsProvider = NotifierProvider<SoundSettingsController, SoundSettingsState>(SoundSettingsController.new);

class SoundSettingsController extends Notifier<SoundSettingsState> {
  @override
  SoundSettingsState build() {
    final prefs = ref.watch(preferencesProvider);
    return (bgm: prefs.getDouble('bgm') ?? .35, ambient: prefs.getDouble('ambient') ?? .8, motion: prefs.getBool('motion') ?? true, autoPlay: prefs.getBool('auto_play') ?? true);
  }
  void setBgm(double v) {
    state = (bgm: v, ambient: state.ambient, motion: state.motion, autoPlay: state.autoPlay);
    ref.read(preferencesProvider).setDouble('bgm', v);
  }
  void setAmbient(double v) {
    state = (bgm: state.bgm, ambient: v, motion: state.motion, autoPlay: state.autoPlay);
    ref.read(preferencesProvider).setDouble('ambient', v);
  }
  void setMotion(bool v) {
    state = (bgm: state.bgm, ambient: state.ambient, motion: v, autoPlay: state.autoPlay);
    ref.read(preferencesProvider).setBool('motion', v);
  }
  void setAutoPlay(bool v) {
    state = (bgm: state.bgm, ambient: state.ambient, motion: state.motion, autoPlay: v);
    ref.read(preferencesProvider).setBool('auto_play', v);
  }
}
