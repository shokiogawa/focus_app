import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../settings/application/sound_settings_controller.dart';
import '../../summer_map/application/scene_controller.dart';
import '../../summer_map/domain/scene.dart';
import '../data/bgm_player.dart';
import '../data/background_audio.dart';

enum BgmStatus { loading, unavailable, ready, playing, paused, error }
final bgmPlayerProvider = Provider<BgmPlayer>((ref) => backgroundPlayer);
final bgmProvider = NotifierProvider<BgmController, BgmStatus>(BgmController.new);

class BgmController extends Notifier<BgmStatus> {
  Future<void> _queue = Future<void>.value();
  int _revision = 0;
  bool _disposed = false;
  String? _loadedAsset;
  bool _applying = false;

  @override
  BgmStatus build() {
    final player = ref.watch(bgmPlayerProvider);
    final subscription = player.playerStates.listen((event) {
      if (_disposed || _loadedAsset == null || _applying) return;
      if (state == BgmStatus.loading || state == BgmStatus.error || state == BgmStatus.unavailable) return;
      state = event.playing && event.processingState == ProcessingState.ready
          ? BgmStatus.playing
          : event.playing ? BgmStatus.ready : BgmStatus.paused;
      // System media controls can change playback outside the Flutter UI.
      ref.read(sceneProvider.notifier).setPlaying(event.playing);
    });
    final errors = player.errors.listen((_) {
      if (!_disposed && _loadedAsset != null) state = BgmStatus.error;
    });
    ref.onDispose(() {
      _disposed = true;
      _revision++;
      unawaited(subscription.cancel());
      unawaited(errors.cancel());
    });
    ref.listen(sceneProvider.select((s) => (s.selected, s.playing)), (previous, next) => _schedule());
    ref.listen(soundSettingsProvider.select((s) => (s.bgm, s.ambient)), (previous, next) => _schedule());
    Future<void>.microtask(() { if (!_disposed) _schedule(); });
    return BgmStatus.loading;
  }

  void _schedule() {
    final revision = ++_revision;
    final scene = ref.read(sceneProvider);
    final volume = ref.read(soundSettingsProvider);
    final asset = scenes[scene.selected].bgmAsset;
    final player = ref.read(bgmPlayerProvider);
    _queue = _queue.then((_) async {
      if (_disposed || revision != _revision) return;
      _applying = true;
      try {
        if (_loadedAsset != asset) {
          _loadedAsset = null;
          state = BgmStatus.loading;
          await player.stop();
          final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
          if (_disposed || revision != _revision) return;
          final assets = manifest.listAssets();
          final stem = asset.replaceFirst('assets/audio/bgm/', '').replaceFirst('.mp3', '');
          final bgm = assets.contains(asset) ? asset : assets.contains('assets/audio/bgm/$stem.wav') ? 'assets/audio/bgm/$stem.wav' : null;
          final ambient = assets.contains('assets/audio/ambient/$stem.m4a') ? 'assets/audio/ambient/$stem.m4a' : assets.contains('assets/audio/ambient/$stem.wav') ? 'assets/audio/ambient/$stem.wav' : null;
          if (bgm == null && ambient == null) {
            state = BgmStatus.unavailable;
            return;
          }
          await player.load(bgm, scenes[scene.selected].title, ambient: ambient);
          if (_disposed) return;
          _loadedAsset = asset;
          if (revision != _revision) return;
        }
        await player.volume(volume.bgm, volume.ambient);
        if (_disposed || revision != _revision) return;
        if (scene.playing) {
          state = BgmStatus.playing;
          unawaited(player.play().catchError((Object error, StackTrace stack) {
            if (!_disposed && revision == _revision) state = BgmStatus.error;
          }));
        } else {
          await player.pause();
          if (!_disposed && revision == _revision) state = BgmStatus.paused;
        }
      } catch (_) {
        _loadedAsset = null;
        if (!_disposed && revision == _revision) state = BgmStatus.error;
      } finally {
        _applying = false;
      }
    });
  }
}
