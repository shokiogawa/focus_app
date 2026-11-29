import 'package:shared_preferences/shared_preferences.dart';

enum PurchaseOption { individual, bundle }

class DemoPurchaseRepository {
  DemoPurchaseRepository(this.prefs)
    : owned = (prefs.getStringList('demoOwned') ?? []).map(int.parse).toSet(),
      complete = prefs.getBool('demoComplete') ?? false;
  final SharedPreferences prefs;
  final Set<int> owned;
  bool complete;
  Future<void> purchase(int scene, PurchaseOption option) async {
    if (option == PurchaseOption.bundle) {
      owned.addAll([6, 7, 8]);
      complete = true;
    } else {
      owned.add(scene);
    }
    await prefs.setStringList('demoOwned', owned.map((e) => e.toString()).toList());
    await prefs.setBool('demoComplete', complete);
  }
}
