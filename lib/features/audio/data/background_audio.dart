import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';

import 'bgm_player.dart';

late BgmPlayer backgroundPlayer;

Future<void> initializeBackgroundAudio() async {
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.music());
  backgroundPlayer = await AudioService.init<BgmPlayer>(
    builder: () => BgmPlayer(session),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.shokiogawa.focusapp.channel.audio',
      androidNotificationChannelName: 'natumori 再生コントロール',
      androidNotificationIcon: 'drawable/ic_natumori_media',
      // Keep paused playback available without requiring a persistent card.
      androidNotificationOngoing: false,
      androidStopForegroundOnPause: false,
    ),
  );
}
