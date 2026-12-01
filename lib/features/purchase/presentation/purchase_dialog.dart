import 'package:material_ui/material_ui.dart';
import '../data/demo_purchase_repository.dart';

Future<PurchaseOption?> showPurchaseDialog(BuildContext context, String title) =>
  const bool.fromEnvironment('ENABLE_DEMO_PURCHASES', defaultValue: false)
  ? showDialog<PurchaseOption>(context: context, builder: (c) => AlertDialog(
    title: Text(title),
    content: const Text('デモ購入です。実際の決済は発生しません。'),
    actions: [
      TextButton(onPressed: () => Navigator.pop(c), child: const Text('戻る')),
      TextButton(onPressed: () => Navigator.pop(c, PurchaseOption.individual), child: const Text('個別 480円（デモ）')),
      TextButton(onPressed: () => Navigator.pop(c, PurchaseOption.bundle), child: const Text('セット 980円（デモ）')),
    ],
  ))
  : showDialog<PurchaseOption>(context: context, builder: (c) => AlertDialog(
    title: Text(title),
    content: const Text('このコンテンツは今後公開予定です。'),
    actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('閉じる'))],
  ));
