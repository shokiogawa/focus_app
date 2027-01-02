import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/strings.dart';
import '../application/focus_timer_controller.dart';

/// Asks before ending a running timer. The countdown continues meanwhile.
class StopTimerDialog extends ConsumerWidget {
  const StopTimerDialog({super.key, required this.resting, required this.elapsedMinutes});

  final bool resting;
  final int elapsedMinutes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Nothing is left to confirm once the timer ends by itself.
    ref.listen(focusTimerProvider.select((s) => s.running), (previous, running) {
      if (running) return;
      final route = ModalRoute.of(context);
      if (route != null && route.isActive) Navigator.of(context).removeRoute(route);
    });
    return AlertDialog(
      title: Text(resting
          ? bilingual(context, '休憩を終わりますか？', 'End this break?')
          : bilingual(context, '集中を終わりますか？', 'End this focus session?')),
      content: resting
          ? null
          : Text(elapsedMinutes < 1
              ? bilingual(context, 'まだ始めたばかりです。', 'You have only just started.')
              : bilingual(context, 'ここまでの$elapsedMinutes分は、記録に残ります。',
                  'Your $elapsedMinutes min so far will be saved.')),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(bilingual(context, '終わる', 'End')),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(bilingual(context, '続ける', 'Keep going')),
        ),
      ],
    );
  }
}
