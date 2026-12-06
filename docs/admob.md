# Natsumori の AdMob 設定

## 開発と Firebase テスト配信

Flutter の Android/iOS プロジェクトは既存の手順で生成する。生成後、対象 OS の設定を適用してから実行する。

```sh
python3 scripts/configure_background_audio.py android
python3 scripts/configure_background_audio.py ios
```

CI と Firebase は同じ準備処理を実行し、Google のテスト用アプリ ID・広告ユニット ID を使う。release モードでビルドする Firebase 配信でもテスト広告になる。

## 本番ビルド

Android の Store release candidate は、本番 ID をネイティブ設定と Flutter ビルドにセットで渡す。iOS の App Store 用 IPA は、既存の署名・エクスポート設定を使い、次の同じ手順で広告設定を渡す。

```sh
defines_dir="$(mktemp -d)"
python3 scripts/configure_background_audio.py ios --production-ad-defines "$defines_dir/admob.json"
fvm flutter build ipa --release --dart-define-from-file="$defines_dir/admob.json"
```

同じ生成済みプロジェクトを開発に戻すときは、対象 OS に対して `--production-ad-defines` を付けずに設定スクリプトを再実行する。

## 共有ワークフローと UMP

`config/admob.json` は mobile-app-platform の同期ワークフローと同じ形式。手動の Verify AdMob IDs は共通ワークフローに `config/admob-spec.json` を渡し、AdMob API の結果と登録済み ID を比較する。AdMob の読み取り用シークレットと、仕様に指定した広告ユニットの表示名が必要。

UMP のフォームは AdMob の「プライバシーとメッセージ」で公開する。フォームと広告リクエスト可否は UMP から取得し、必要な場合は設定画面に「広告のプライバシー設定」を表示する。集中タイマー稼働中は広告を表示しない（休憩タイマーの稼働中も含む）。自然完了した集中セッションが 3 回以上あり、前回の表示試行から 30 分以上経過した場合に、準備済みの全画面広告を完了時に表示する。30 分の間隔はアプリ再起動後にも適用される。
