/// Only portrait loops are bundled. Never start a decoder in the background.
bool shouldPlaySceneLoop({
  required bool enabled,
  required bool foreground,
  required bool portrait,
}) =>
    enabled && foreground && portrait;
