/// Only portrait loops are bundled. Never start a decoder in the background.
bool shouldPlaySceneLoop({
  required bool enabled,
  required bool foreground,
  required bool portrait,
}) =>
    enabled && foreground && portrait;

/// Avoid cropping a landscape clip into a portrait background or vice versa.
bool canPlaySceneVideo({
  required double width,
  required double height,
  required bool portrait,
}) {
  if (!width.isFinite || !height.isFinite || width <= 0 || height <= 0) {
    return false;
  }
  return portrait ? height > width : width > height;
}
