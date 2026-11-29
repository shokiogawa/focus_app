import 'package:just_audio_background/just_audio_background.dart';

Future<void> initializeBackgroundAudio() => JustAudioBackground.init(
  androidNotificationChannelId: 'com.shokiogawa.focusapp.channel.audio',
  androidNotificationChannelName: 'あの夏のつづき BGM',
  androidNotificationOngoing: true,
  androidStopForegroundOnPause: false,
);
