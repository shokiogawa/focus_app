import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A saved session whose title and tags can still be added.
typedef PendingFocusDetails = ({DateTime started, int seconds, bool completed});

final pendingFocusDetailsProvider =
    NotifierProvider<PendingFocusDetailsController, PendingFocusDetails?>(PendingFocusDetailsController.new);

class PendingFocusDetailsController extends Notifier<PendingFocusDetails?> {
  /// Shorter sessions are saved without asking for details.
  static const minimumSeconds = 60;

  @override
  PendingFocusDetails? build() => null;

  void offer(PendingFocusDetails session) {
    if (session.completed || session.seconds >= minimumSeconds) state = session;
  }

  void clear() => state = null;
}
