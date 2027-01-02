import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import 'timer_notifications.dart';

/// Hands the deadline to the OS so the alert arrives while the app is closed.
class LocalTimerNotifications implements TimerNotifications {
  LocalTimerNotifications(this._prefs);

  static const _id = 1;
  static const _askedKey = 'notification_permission_asked';

  final SharedPreferences _prefs;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void> _queue = Future<void>.value();
  int _revision = 0;

  Future<void> initialize() => _guard(() async {
        await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('ic_natumori_timer'),
            iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
          ),
        );
      });

  @override
  Future<void> schedule(DateTime at, {required bool resting}) {
    final revision = ++_revision;
    return _queue = _queue.then((_) => _guard(() async {
          await _plugin.cancel(id: _id);
          if (revision != _revision) return;
          await _askPermissionOnce();
          // The timer may have been stopped while the permission prompt was open.
          if (revision != _revision || !at.isAfter(DateTime.now())) return;
          final locale = basicLocaleListResolution(
            WidgetsBinding.instance.platformDispatcher.locales,
            const [Locale('ja'), Locale('en')],
          );
          final ja = locale.languageCode == 'ja';
          await _plugin.zonedSchedule(
            id: _id,
            title: resting
                ? (ja ? '休憩おわり' : 'Break is over')
                : (ja ? '集中おつかれさまでした' : 'Focus complete'),
            body: resting
                ? (ja ? '次の集中を始めましょう。' : 'Ready for the next session?')
                : (ja ? 'アプリを開くと、絵日記が更新されています。' : 'Open the app to see your diary page.'),
            scheduledDate: tz.TZDateTime.from(at, tz.UTC),
            notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                'com.shokiogawa.focusapp.channel.timer',
                ja ? 'タイマーの終了' : 'Timer finished',
                importance: Importance.high,
                priority: Priority.high,
                category: AndroidNotificationCategory.alarm,
              ),
              iOS: const DarwinNotificationDetails(
                presentBanner: true,
                presentList: true,
                presentSound: true,
              ),
            ),
            androidScheduleMode: await _scheduleMode(),
          );
        }));
  }

  @override
  Future<void> cancel() {
    _revision++;
    return _queue = _queue.then((_) => _guard(() => _plugin.cancel(id: _id)));
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<AndroidScheduleMode> _scheduleMode() async =>
      await _android?.canScheduleExactNotifications() ?? true
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

  Future<void> _askPermissionOnce() async {
    if (_prefs.getBool(_askedKey) ?? false) return;
    await _prefs.setBool(_askedKey, true);
    await _android?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, sound: true);
  }

  /// The timer must keep working even when notifications fail.
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      debugPrint('Timer notification failed: $error');
    }
  }
}
