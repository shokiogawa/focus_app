# 開発規約 — Feature First

## 基本方針
Flutter 3.50.1 (.fvmrc) / Riverpod 3 / Feature First。画面とロジックを分離する。新機能は関連 Feature に追加し、main.dart や app_shell.dart に業務ロジックを集約しない。

## 現在の構成
```text
lib/
  main.dart                         # 初期化・ProviderScope
  app.dart                          # MaterialApp
  app_shell.dart                    # ナビゲーション・画面とProviderの接続
  core/
    providers/preferences_provider.dart
    theme/app_theme.dart
  features/
    home/
      presentation/home_page.dart
      presentation/scene_motion_background.dart
      application/scene_motion_cycle.dart
    summer_map/
      domain/scene.dart
      application/scene_controller.dart
      presentation/summer_map_page.dart
      presentation/scene_artwork.dart
    focus_timer/
      application/focus_timer_controller.dart
      application/pending_focus_details.dart
      data/timer_notifications.dart
      data/local_timer_notifications.dart
      presentation/stop_timer_dialog.dart
    focus_records/
      application/focus_records_controller.dart
      data/focus_records_repository.dart
      presentation/focus_records_page.dart
    summer_diary/
      domain/diary_entry.dart
      data/diary_notes_repository.dart
      application/diary_controller.dart
      presentation/summer_diary_page.dart
    purchase/
      application/purchase_controller.dart
      data/demo_purchase_repository.dart
      presentation/purchase_dialog.dart
    settings/
      application/sound_settings_controller.dart
      presentation/settings_page.dart
      presentation/sound_controls.dart
    audio/
      application/bgm_controller.dart
      data/bgm_player.dart
      data/background_audio.dart
  shared/widgets/ad_placeholder.dart
assets/
  branding/                         # natumori launcher icon
  images/
  audio/bgm/
  audio/ambient/
  videos/
```

## レイヤーの責務
- presentation: Page / Widget / Dialog。描画、入力受付、画面遷移、コールバック。SDK・永続化・業務判定を直接実装しない。
- application: Riverpod Provider / Notifier / Controller。状態遷移、ユースケース、Feature間の連携。BuildContext や Widget に依存しない。
- domain: モデル、値、業務ルール。新規モデルは原則 Flutter UI や外部 SDK に依存させない。既存 Scene の IconData は将来分離する余地がある。
- data: Repository / Player / 外部 SDK アダプター。取得・保存・再生などの技術的処理を担当。presentation を参照しない。
- core: アプリ全体で使う初期化、依存性注入、テーマ等。
- shared: 複数 Feature で利用する汎用 Widget。特定 Feature の業務ロジックを置かない。
- 必要なレイヤーだけ作る。空ディレクトリや不要な抽象化は作らない。

## Riverpod
- ProviderScope をエントリポイントに置き、依存は Provider で注入する。
- 状態変更は原則 NotifierProvider。State は immutable とし、コレクションも外部から変更できないようにする。
- Provider は担当 Feature の application に置く。共通依存のみ core/providers。
- UI は ref.watch で購読、イベントは ref.read(provider.notifier) で呼び出す。純粋な Widget は値とコールバックを受け取る。
- 派生状態は Provider で算出する。select で不要な再描画を抑える。
- タイマー、プレイヤー、購読は ref.onDispose で解放する。非同期処理の競合・破棄後の更新を防止する。
- ChangeNotifier や業務状態の setState への逆戻りはしない。局所的な表示状態の setState は許容。
- コード生成は現時点では導入しない。

## データとアセット
- SharedPreferences の既存キー (records, demoOwned, demoComplete, bgm, ambient, motion) を維持する。変更には移行処理を用意する。
- 新規永続化処理は data 層に分離する。既存 sound_settings_controller の直接保存は今後整理する。
- 風景のアセット対応は Scene に集約する。assets/images/*.webp と assets/audio/bgm/*.mp3 は同じベース名で対応する。
- 素材未登録時の代替表示と再生不可状態を維持する。BGM は just_audio を data 層でラップする。
- 本番課金とデモ課金を混同しない。

## 機能仕様書

- 新しい機能や既存機能の仕様変更では、機能単位で `docs/features/` に仕様書を追加または更新し、実装と同じPRに含める。
- 関連する仕様書があれば実装前に確認する。仕様書にはユーザーから見える挙動、主要な設定と初期値、例外や制約を記載し、実装に合わせて更新する。
- シーンのBGMと環境音の割り当ては [シーンの音声](docs/features/scene-audio.md) を参照する。

## テスト方針
- ロジックのユニットテストのみ追加する。Widget テスト・Golden テストは不要。
- test/features/<feature>/<layer>/ に lib と対応するテストを置く。共通テストヘルパーは test/support/ に置く。
- Controller、Repository、domain の計算・状態遷移・境界値・永続化を優先する。
- Riverpod は ProviderContainer と override、SharedPreferences は setMockInitialValues で分離する。実機 SDK に依存するロジックは fake を注入して検証する。
- タイマーの経過時間などは実時間待機に依存せず、必要に応じて時計を注入する。新規ロジックやバグ修正には対応するユニットテストを追加する。

## 開発・検証
- 開発は dev、main 反映は PR 経由。main へ直接コミットしない。
- Flutter の固定バージョンは変更指示なしに更新しない。
- flutter pub get、flutter analyze、flutter test（テストがある場合）を実行し、実行できない場合は明記する。
- CI は main/dev への push・PR で analyze とテストを自動実行する。main 向け PR と main への push では Android release build と iOS unsigned release build も実行する。手動 CI でも両方を実行する。
- main へのマージ前に CI の全チェック成功を確認する。マージ後も main の CI 結果を確認する。確認できない場合は成功と報告せず、マージ前であれば保留する。
- Firebase 配信・署名付き IPA 作成は独立した手動ワークフローのまま維持する。現状の Firebase 配信条件は main のみ。
- 秘密鍵・署名情報・認証情報は GitHub Secrets に置く。ソースに含めない。
- 構成を変更した場合はこのファイルも更新する。既存機能の挙動を変える場合は明示する。

## 素材同期
- 風景画像は assets/images/ の Git 管理を正本とする。scripts/sync_drive_assets.py は Google Drive の focus_app_assets/{bgm,ambient,videos} から音声と動画を取得し、対応する assets/ 以下へ変換する。
- 認証情報は GOOGLE_DRIVE_SERVICE_ACCOUNT_JSON に保管する。Drive は閲覧権限のみ。未登録の素材を削除しない。
- Sync Drive assets は毎日03:23 JSTまたは手動実行。dev にのみ変更をコミットする。GITHUB_TOKEN による push は通常の push CI を起動しないため、main 反映前に PR を作成または更新し、対象コミットの全 CI を確認する。
- ホームでは画面の向きと一致する動画素材がある場合、50秒の静止画表示後に動画を1回再生する。画面と動画の向きが異なる場合や、動き設定OFF・素材なし・再生失敗時は静止画を維持する。素材名は画像・BGM・動画で Scene のベース名を共通にする。

- ビルドに同梱する和風BGMの8曲は非公開の `focus_app_assets/private_bgm` に保存する。定期同期の対象に含めず、main の Firebase 配信ビルドでのみ音源のハッシュを検証して同梱する。音源入りの APK・IPA を公開 GitHub の成果物にアップロードしない。

## アプリ名・アイコン
- 表示名は `natumori`。既存の Android applicationId、iOS Bundle ID、Dart package 名は維持する。
- `assets/branding/natumori_icon.png` を正本とし、プラットフォーム生成後に `flutter pub get` と `python3 scripts/generate_launcher_icons.py android|ios`（対象OSを指定） を実行する。

## 縦画面ホーム
- 風景は縦長9:16を推奨し、画像・動画は BoxFit.cover で背景全体を埋める。タイマーと操作は下部に重ね、上部に場面名を表示する。既存の集中・休憩・BGM・場面選択の機能を維持する。
