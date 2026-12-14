import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../../summer_map/domain/scene.dart';
import '../../summer_map/presentation/scene_artwork.dart';
import '../application/scene_motion_cycle.dart';

class SceneMotionBackground extends StatefulWidget {
  const SceneMotionBackground({super.key, required this.scene, required this.enabled});
  final Scene scene;
  final bool enabled;

  @override
  State<SceneMotionBackground> createState() => _SceneMotionBackgroundState();
}

class _SceneMotionBackgroundState extends State<SceneMotionBackground>
    with WidgetsBindingObserver {
  bool? _portrait;
  VideoPlayerController? _player;
  bool _visible = false;
  bool _foreground = true;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _foreground = WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final portrait = MediaQuery.orientationOf(context) == Orientation.portrait;
    if (_portrait == portrait) return;
    _portrait = portrait;
    _restart();
  }

  @override
  void didUpdateWidget(covariant SceneMotionBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scene.loopAsset != widget.scene.loopAsset ||
        oldWidget.enabled != widget.enabled) {
      _restart();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final foreground = state == AppLifecycleState.resumed;
    if (_foreground == foreground) return;
    _foreground = foreground;
    _restart();
    if (mounted) setState(() {});
  }

  void _restart() {
    _generation++;
    _release();
    if (shouldPlaySceneLoop(
      enabled: widget.enabled,
      foreground: _foreground,
      portrait: _portrait == true,
    )) {
      unawaited(_play(_generation));
    }
  }

  void _release() {
    final player = _player;
    _player = null;
    _visible = false;
    if (player != null) {
      player.removeListener(_onVideo);
      unawaited(player.dispose());
    }
  }

  bool _valid(int generation) => mounted && generation == _generation;

  Future<void> _play(int generation) async {
    try {
      final asset = widget.scene.loopAsset;
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      if (!_valid(generation) || !manifest.listAssets().contains(asset)) return;
      final player = VideoPlayerController.asset(
        asset,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      _player = player;
      await player.initialize();
      if (!_valid(generation)) return;
      final size = player.value.size;
      if (!canPlaySceneVideo(
        width: size.width,
        height: size.height,
        portrait: true,
      )) {
        _fallback();
        return;
      }
      await player.setVolume(0);
      if (!_valid(generation)) return;
      await player.setLooping(true);
      if (!_valid(generation)) return;
      player.addListener(_onVideo);
      await player.play();
      if (_valid(generation)) setState(() => _visible = true);
    } catch (_) {
      if (_valid(generation)) _fallback();
    }
  }

  void _onVideo() {
    if (_player?.value.hasError == true) _fallback();
  }

  void _fallback() {
    _generation++;
    _release();
    setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _generation++;
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = _player;
    if (!_visible || player == null) {
      return SceneArtwork(scene: widget.scene, fit: BoxFit.cover);
    }
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: player.value.size.width,
          height: player.value.size.height,
          child: VideoPlayer(player),
        ),
      ),
    );
  }
}
