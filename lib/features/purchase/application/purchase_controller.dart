import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/preferences_provider.dart';
import '../data/demo_purchase_repository.dart';

typedef PurchaseState = ({Set<int> owned, bool complete});
final purchaseRepositoryProvider = Provider<DemoPurchaseRepository>((ref) => DemoPurchaseRepository(ref.watch(preferencesProvider)));
final purchaseProvider = NotifierProvider<PurchaseController, PurchaseState>(PurchaseController.new);

class PurchaseController extends Notifier<PurchaseState> {
  PurchaseState _snapshot(DemoPurchaseRepository r) => (owned: Set<int>.unmodifiable(r.owned), complete: r.complete);
  @override
  PurchaseState build() => _snapshot(ref.watch(purchaseRepositoryProvider));
  Future<void> purchase(int scene, PurchaseOption option) async {
    final repository = ref.read(purchaseRepositoryProvider);
    await repository.purchase(scene, option);
    if (ref.mounted) state = _snapshot(repository);
  }
}
