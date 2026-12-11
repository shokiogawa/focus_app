# focus_app

## 開発環境

Flutter のバージョンは FVM で 3.50.1 に固定しています。FVM をインストールした後、プロジェクトのルートで次を実行してください。

```sh
fvm install
fvm flutter pub get
fvm flutter run
```

以降も Flutter コマンドは `fvm flutter` を使って実行します。

## コンセプト

あの頃体験した、もしくは体験できなかった夏を追体験できるアプリ。

### 仮説

- 夏の懐かしい音声や環境音を聞きたいユーザーがいる。
- その音を聞きながら勉強や作業をする学生や会社員は多い。

### 提供できる価値

- 画像で夏の雰囲気を味わい、BGMと環境音でその風景に没頭できる。
- 勉強や作業に使える集中タイマーを設定できる。
- 集中記録を分析し、あとからどのくらい勉強・作業したか振り返れる。
- 作業用BGMの視聴からタイマー、記録まで、YouTubeを開かずアプリ内で完結できる。
- 画面を閉じたり他のアプリを使ったりしている間も、バックグラウンドで音を再生できる。

### YouTubeで作業用BGMを聴く場合との差別化

風景に合わせた音、バックグラウンド再生、集中タイマー、勉強・作業時間の記録と分析を一つのアプリで使える。BGMと環境音の音量は個別に調整できる。

## 音源

各シーンの環境音は、そのシーン名の `assets/audio/ambient/*.m4a` に収録しています。環境音の中心は、駅と夜の自習では風、田んぼと縁側ではひぐらし、川辺と花火では川の流れ、秘密基地では焚き火です。二人の勉強会では夜の虫、夏祭りでは人のざわめきが聞こえます。風鈴は縁側、夜の自習、二人の勉強会、夏祭りで控えめに鳴ります。花火では川の音に打ち上げ音が重なります。シーン専用のBGMがある場合は優先し、未収録のシーンでは共通BGMを再生します。

- 共通BGM [Dream Culture — Kevin MacLeod](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1300046)（[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)）
- 縁側BGM [Somewhere Sunny (ver 2) — Kevin MacLeod](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1100567)（[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)）
- 焚き火 [Campfire on the Beach — RyanKingArt](https://freesound.org/people/RyanKingArt/sounds/695769/)（[CC0](https://creativecommons.org/publicdomain/zero/1.0/)）
- ひぐらし [Tanna japonensis v01 — Σ64](https://commons.wikimedia.org/wiki/File:Tanna_japonensis_v01.ogg)（[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)、抜粋・ミックス）
- 川 [Babbling brook at Sentinel Dome](https://freesound.org/people/loudernoises/sounds/696686/)、風 [Soft dry leaves in the wind](https://freesound.org/people/micahwgoldstein/sounds/788811/)、風鈴 [Furin japanese wind chime](https://freesound.org/people/ayustat2001/sounds/501168/)、花火 [fireworks](https://freesound.org/people/loganzsound/sounds/774236/)（すべて [CC0](https://creativecommons.org/publicdomain/zero/1.0/)）

- 夜の虫 [cherping summer night crickets — Dashman71](https://freesound.org/people/Dashman71/sounds/477863/)、祭りのざわめき [Crowd Walking on Gravel Towards Temple — timothyd4y](https://freesound.org/people/timothyd4y/sounds/473792/)（いずれも [CC0](https://creativecommons.org/publicdomain/zero/1.0/)）
