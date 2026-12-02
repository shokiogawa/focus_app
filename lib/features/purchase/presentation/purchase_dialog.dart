import '../../../core/localization/strings.dart';
import 'package:material_ui/material_ui.dart';
import '../data/demo_purchase_repository.dart';

Future<PurchaseOption?> showPurchaseDialog(BuildContext context, String title) =>
  const bool.fromEnvironment('ENABLE_DEMO_PURCHASES', defaultValue: false)
  ? showDialog<PurchaseOption>(context: context, builder: (c) => AlertDialog(
    title: Text(title),
    content: Text(tr(c, 'デモ購入です。実際の決済は発生しません。')),
    actions: [
      TextButton(onPressed: () => Navigator.pop(c), child: Text(tr(c, '戻る'))),
      TextButton(onPressed: () => Navigator.pop(c, PurchaseOption.individual), child: Text(tr(c, '個別 480円（デモ）'))),
      TextButton(onPressed: () => Navigator.pop(c, PurchaseOption.bundle), child: Text(tr(c, 'セット 980円（デモ）'))),
    ],
  ))
  : showDialog<PurchaseOption>(context: context, builder: (c) => AlertDialog(
    title: Text(title),
    content: Text(tr(c, 'このコンテンツは今後公開予定です。')),
    actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(tr(c, '閉じる')))],
  ));
