import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/widgets.dart';

import 'audio_diagnostics.dart';

import 'media_card_state.dart';
import 'playback_intent.dart';

class BgmPlayer extends BaseAudioHandler {
  final AudioPlayer _player = AudioPlayer(handleInterruptions: false);
  final AudioPlayer _ambient = AudioPlayer(
    handleAudioSessionActivation: false,
    handleInterruptions: false,
  );
  final _intent = PlaybackIntent();
  final _mediaCommands = StreamController<bool>.broadcast();
  final _errors = StreamController<Object>.broadcast();
  bool _hasBgm = false, _hasAmbient = false;
  bool _loading = false;
  bool _hasSource = false;
  bool _disposed = false;
  Future<void> _queue = Future<void>.value();
  late final StreamSubscription<PlayerState> _subscription;
  late final StreamSubscription<AudioInterruptionEvent> _interruptions;
  late final StreamSubscription<void> _routeChanges;
  late final StreamSubscription<PlayerException> _primaryErrors;
  late final StreamSubscription<PlayerException> _ambientErrors;

  StreamSubscription<PlayerState>? _ambientDiagnostics;
  AppLifecycleListener? _lifecycleDiagnostics;

  BgmPlayer(AudioSession session) {
    if (AudioDiagnostics.enabled) {
      _lifecycleDiagnostics = AppLifecycleListener(
        onStateChange: (state) => _trace('app:${state.name}'),
      );
      _ambientDiagnostics = _ambient.playerStateStream.listen((event) {
        _trace('ambient:${event.processingState.name}/${event.playing}');
      });
    }
    _primaryErrors = _player.errorStream.listen((error) {
      _trace('primary_error');
      _errors.add(error);
    });
    _ambientErrors = _ambient.errorStream.listen((error) {
      _trace('ambient_error');
      _errors.add(error);
    });
    _subscription = _player.playerStateStream.listen((event) {
      if (_loading || _disposed) return;
      _trace('primary:${event.processingState.name}/${event.playing}');
      _publishMediaState(event);
      // Only the primary acquires audio focus. Keep an already playing
      // ambience layer through primary rebuffering, but only start it on ready.
      if (_intent.shouldPlayAmbient(
        available: _hasAmbient,
        primaryReadyAndPlaying:
            event.playing && event.processingState == ProcessingState.ready,
        primaryBufferingAndPlaying:
            event.playing && event.processingState == ProcessingState.buffering,
        ambientAlreadyPlaying: _ambient.playing,
      )) {
        if (!_ambient.playing) _observe(_ambient.play());
      } else if (_ambient.playing) {
        _observe(_ambient.pause());
      }
    });
    _interruptions = session.interruptionEventStream.listen((event) {
      _trace('interruption:${event.type.name}/${event.begin}');
      if (event.type == AudioInterruptionType.unknown) {
        // An unknown end can also mean the OS did not authorize resuming.
        _stopForExternalChange();
      } else {
        if (event.begin) {
          _intent.interrupt();
        } else {
          _intent.endInterruption();
        }
        _observe(_enqueue(_applyIntent));
      }
    });
    _routeChanges = session.becomingNoisyEventStream.listen((_) {
      _trace('route_change');
      _stopForExternalChange();
    });
  }

  void _trace(String event) {
    if (!AudioDiagnostics.enabled || _disposed) return;
    AudioDiagnostics.shared.record(
      '$event allowed=${_intent.shouldPlay}'
      ' primary=${_player.playing}/${_player.processingState.name}'
      '@${_player.position.inMilliseconds}'
      ' ambient=${_ambient.playing}/${_ambient.processingState.name}'
      '@${_ambient.position.inMilliseconds}',
    );
  }

  void _stopForExternalChange() {
    _intent.cancelInterruption();
    _mediaCommands.add(false);
    _observe(_enqueue(_applyIntent));
  }

  void _observe(Future<void> operation) {
    unawaited(operation.catchError((Object error, StackTrace stack) {
      if (!_disposed) {
        _trace('command_error');
        _errors.add(error);
      }
    }));
  }

  Future<void> _enqueue(Future<void> Function() operation) {
    final next = _queue.then((_) async {
      if (!_disposed) await operation();
    });
    _queue = next.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return next;
  }

  void _publishMediaState(PlayerState state) {
    playbackState.add(mediaCardState(
      state,
      position: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
    ));
  }

  PlayerState get playerState => _player.playerState;
  Stream<PlayerState> get playerStates => _player.playerStateStream;
  Stream<bool> get mediaCommands => _mediaCommands.stream;
  Stream<Object> get errors => _errors.stream;

  Future<void> load(String? bgm, String title, {String? ambient}) =>
      _enqueue(() async {
        _trace('load');
        _loading = true;
        _hasSource = false;
        try {
          await _ambient.stop();
          await _player.stop();
          _hasBgm = bgm != null;
          _hasAmbient = bgm != null && ambient != null;
          await _player.setAudioSource(AudioSource.asset(bgm ?? ambient!));
          await _player.setLoopMode(LoopMode.one);
          if (_hasAmbient) {
            await _ambient.setAudioSource(AudioSource.asset(ambient!));
            await _ambient.setLoopMode(LoopMode.one);
          }
          _hasSource = true;
          mediaItem.add(MediaItem(
            id: bgm ?? ambient!,
            title: title,
            displayTitle: title,
            displaySubtitle: 'natumori',
            artist: 'natumori',
          ));
        } finally {
          _loading = false;
          _publishMediaState(_player.playerState);
        }
      });

  Future<void> volume(double bgm, double ambient) => _enqueue(() async {
        await _player.setVolume(
          (_hasBgm ? bgm : ambient).clamp(0.0, 1.0).toDouble(),
        );
        await _ambient.setVolume(ambient.clamp(0.0, 1.0).toDouble());
      });

  Future<void> setRequestedPlaying(bool playing) {
    _intent.request(playing);
    _trace('request:$playing');
    return _enqueue(_applyIntent);
  }

  Future<void> _applyIntent() async {
    if (!_intent.shouldPlay) {
      await _player.pause();
      await _ambient.pause();
    } else if (_hasSource && !_player.playing) {
      // just_audio's play future lasts until playback stops.
      _observe(_player.play());
    }
  }

  Future<void> _mediaRequest(bool playing) {
    final result = setRequestedPlaying(playing);
    _mediaCommands.add(playing);
    return result;
  }

  @override
  Future<void> pause() => _mediaRequest(false);

  @override
  Future<void> stop() {
    _intent.request(false);
    _trace('request:stop');
    _mediaCommands.add(false);
    return _enqueue(() async {
      await _player.stop();
      await _ambient.stop();
    });
  }

  @override
  Future<void> play() => _mediaRequest(true);

  Future<void> dispose() async {
    _disposed = true;
    _lifecycleDiagnostics?.dispose();
    await _ambientDiagnostics?.cancel();
    await _subscription.cancel();
    await _interruptions.cancel();
    await _routeChanges.cancel();
    await _primaryErrors.cancel();
    await _ambientErrors.cancel();
    await _queue;
    await _ambient.dispose();
    await _player.dispose();
    await _mediaCommands.close();
    await _errors.close();
  }
}
