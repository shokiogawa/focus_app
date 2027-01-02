/// Alerts the user when the running timer reaches its deadline.
abstract interface class TimerNotifications {
  /// Replaces any pending alert with one at [at].
  Future<void> schedule(DateTime at, {required bool resting});

  /// Removes the pending alert.
  Future<void> cancel();
}

/// Used where no platform notifications are available, such as unit tests.
class NoTimerNotifications implements TimerNotifications {
  const NoTimerNotifications();

  @override
  Future<void> schedule(DateTime at, {required bool resting}) async {}

  @override
  Future<void> cancel() async {}
}
