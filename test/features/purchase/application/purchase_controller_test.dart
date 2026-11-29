import 'package:flutter_test/flutter_test.dart';
import 'package:focus_app/core/providers/preferences_provider.dart';
import 'package:focus_app/features/purchase/application/purchase_controller.dart';
import 'package:focus_app/features/purchase/data/demo_purchase_repository.dart';
import '../../../support/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('individual purchase is idempotent and persists ownership', () async {
    final c = await testContainer();
    final p = c.read(purchaseProvider.notifier);
    await p.purchase(6, PurchaseOption.individual);
    await p.purchase(6, PurchaseOption.individual);
    final s = c.read(purchaseProvider);
    expect(s.owned, {6});
    expect(s.complete, isFalse);
    expect(() => s.owned.add(7), throwsUnsupportedError);
    expect(DemoPurchaseRepository(c.read(preferencesProvider)).owned, {6});
  });
  test('bundle unlocks all paid scenes and sets complete', () async {
    final c = await testContainer();
    await c.read(purchaseProvider.notifier).purchase(6, PurchaseOption.bundle);
    final s = c.read(purchaseProvider);
    expect(s.owned, {6, 7, 8});
    expect(s.complete, isTrue);
    final restored = DemoPurchaseRepository(c.read(preferencesProvider));
    expect(restored.owned, {6, 7, 8});
    expect(restored.complete, isTrue);
  });
  test('ownership and completion restore from preferences', () async {
    final c = await testContainer({'demoOwned': ['6', '7', '8'], 'demoComplete': true});
    expect(c.read(purchaseProvider).owned, {6, 7, 8});
    expect(c.read(purchaseProvider).complete, isTrue);
  });
}
