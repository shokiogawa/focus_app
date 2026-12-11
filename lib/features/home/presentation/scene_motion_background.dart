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
  final _cycle = SceneMotionCycle();
  VideoPlayerController? _player;
  bool _visible = false;
  bool _foreground = true;
  int _generation = 0;
  bool _finishing = false;
  bool? _portrait;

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
    if (oldWidget.scene.videoAsset != widget.scene.videoAsset ||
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
    _cycle.cancel();
    _release();
    if (widget.enabled && _foreground) {
      final generation = _generation;
      _cycle.schedule(() => unawaited(_play(generation)));
    }
  }

  void _release() {
    final player = _player;
    _player = null;
    _visible = false;
    _finishing = false;
    if (player != null) {
      player.removeListener(_onVideo);
      unawaited(player.dispose());
    }
  }

  bool _valid(int generation) => mounted && generation == _generation;

  Future<void> _play(int generation) async {
    try {
      final asset = widget.scene.videoAsset;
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
        portrait: _portrait == true,
      )) {
        _release();
        return;
      }
      await player.setVolume(0);
      if (!_valid(generation)) return;
      await player.setLooping(false);
      if (!_valid(generation)) return;
      player.addListener(_onVideo);
      setState(() => _visible = true);
      await player.play();
    } catch (_) {
      if (_valid(generation)) {
        _restart();
        setState(() {});
      }
    }
  }

  void _onVideo() {
    final player = _player;
    if (player == null || _finishing) return;
    if (player.value.hasError || player.value.isCompleted) {
      _finishing = true;
      final generation = _generation;
      setState(() => _visible = false);
      unawaited(Future<void>.delayed(const Duration(milliseconds: 350), () {
        if (!_valid(generation)) return;
        _restart();
        setState(() {});
      }));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _generation++;
    _cycle.cancel();
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = _player;
    return Stack(fit: StackFit.expand, children: [
      SceneArtwork(scene: widget.scene, fit: BoxFit.cover),
      if (player != null && player.value.isInitialized)
        AnimatedOpacity(
          opacity: _visible ? 1 : 0,
          duration: const Duration(milliseconds: 300),
          child: ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: player.value.size.width,
                height: player.value.size.height,
                child: VideoPlayer(player),
              ),
            ),
          ),
        ),
    ]);
  }
}
