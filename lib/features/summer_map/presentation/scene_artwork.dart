import 'package:material_ui/material_ui.dart';
import '../domain/scene.dart';

/// Shared image renderer for the player and scene catalogue.
class SceneArtwork extends StatelessWidget {
  const SceneArtwork({super.key, required this.scene, this.fit = BoxFit.cover});
  final Scene scene;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => Image.asset(
    scene.imageAsset,
    fit: fit,
    excludeFromSemantics: true,
    errorBuilder: (context, error, stackTrace) => ColoredBox(
      color: const Color(0xff263a30),
      child: Center(child: Icon(scene.icon, color: const Color(0xffa7bfa9))),
    ),
  );
}
