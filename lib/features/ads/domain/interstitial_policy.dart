class InterstitialPolicy {
  static const cooldown = Duration(minutes: 30);

  bool _startedHere = false;
  int _completions = 0;

  bool onTimerChanged({
    required bool wasRunning,
    required bool running,
    required bool wasResting,
    required bool resting,
    required bool naturallyCompleted,
    required bool foreground,
  }) {
    if (!wasRunning && running) _startedHere = !resting;
    if (!wasRunning || running) return false;
    final eligible =
        _startedHere && naturallyCompleted && !wasResting && foreground;
    _startedHere = false;
    if (eligible) _completions++;
    return eligible;
  }

  bool canShow(DateTime now, DateTime? lastAttempt) =>
      _completions >= 3 &&
      (lastAttempt == null || now.difference(lastAttempt) >= cooldown);

  void markAttempt() => _completions = 0;
}
