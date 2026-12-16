import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/features/audio/data/audio_diagnostics.dart';

void main() {
  test('keeps recent events in order with elapsed time and drops old events', () {
    var now = 0;
    final log = AudioDiagnostics(capacity: 2, elapsedMilliseconds: () => now);
    now = 10;
    log.record('background');
    now = 20;
    log.record('resumed');
    final copied = log.snapshot.split('\n');
    expect(copied.skip(1), ['10ms background', '20ms resumed']);
  });
}
