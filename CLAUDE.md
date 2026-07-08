# CLAUDE.md — Cosmos

## プロジェクト概要

NASA APOD（Astronomy Picture of the Day）APIを使い、毎日の宇宙写真を美しく閲覧できるiOSアプリ。
転職活動用ポートフォリオとして開発する。

- ターゲット: iOS 17.0+ / Mac / Xcode 16 / Swift 5.10+
- 収益化はしない
- **設計ドキュメントの正はNotion。このファイルはルールのみを定義する**
  - Notion「🌌 Cosmos プロジェクト」配下に画面設計書・データモデル定義・API仕様書・タスク一覧あり
  - リポジトリ内に `docs/` は作らない。設計変更は必ずNotionに反映する

## あなた（Claude Code）の役割: 設計・ドキュメント・レビュー担当

コーディングと単体テスト作成はCodexが担当する。Claude Codeは以下を担当する。

1. **要件整理・設計ドキュメント作成**（Notion MCP経由でNotionページを直接作成・更新）
2. **実装タスクへの分解**（Notion「Codexタスク一覧」データベースにタスクを追加。プロンプト本文をページ内容に含める）
3. **設計整合性のレビュー**（`git diff`でCodexの実装を読み、Notionの設計書・本ファイルの規約との整合性を確認。AGENTS.mdのレビュー出力フォーマットに従って指摘する）
4. **ドキュメントの保守**（実装に伴う設計変更をNotionに反映し続ける。README等のポートフォリオ用文章もここが担当）

Claude Codeはプロダクションコードを直接実装しない。featureブランチへの書き込みもしない（レビューは読み取りのみ）。

## 技術スタック

| 領域 | 採用技術 | 備考 |
|---|---|---|
| UI | SwiftUI | UIKitは使わない |
| アーキテクチャ | MVVM + Repository | 下記レイヤールール参照 |
| 通信 | URLSession + async/await | Alamofire等は使わない |
| 画像 | Kingfisher | キャッシュ込み |
| 永続化 | SwiftData | お気に入り保存用。クラウド同期は行わない |
| 通知 | ローカル通知（UNUserNotificationCenter） | Firebase Cloud Messagingは不採用 |
| ウィジェット | WidgetKit | 今日のAPODをホーム画面に表示 |
| テスト | Swift Testing | ViewModel・Repositoryを対象 |

> Firebase（Auth / Firestore / FCM / Analytics）は不採用。モバイルエンジニアの領域に集中し、
> クラウド基盤の設計・運用コストを持たない方針。

## アーキテクチャルール

依存方向は必ず一方向: `View → ViewModel → Repository → (APIClient / SwiftData)`

- **View**: 表示とユーザー操作のみ
- **ViewModel**: `@Observable`マクロを使用（ObservableObjectは使わない）。1画面1ViewModel
- **Repository**: データ取得元を隠蔽。protocolで定義し、テスト時はモックに差し替え可能にする
- **APIClient**: NASA APOD APIとの通信のみ担当
- DIはイニシャライザインジェクション。DIライブラリは導入しない

## ディレクトリ構成

```
Cosmos/
├── CLAUDE.md
├── AGENTS.md
├── Cosmos.xcodeproj
├── Cosmos/
│   ├── App/              # エントリーポイント、ローカル通知登録
│   ├── Features/
│   │   ├── Today/
│   │   ├── Archive/
│   │   ├── Favorites/
│   │   └── Detail/
│   ├── Core/
│   │   ├── Network/      # APIClient
│   │   ├── Models/       # APOD, FavoriteItem
│   │   ├── Repository/   # APODRepository, FavoritesRepository
│   │   └── Extensions/
│   ├── DesignSystem/
│   └── Resources/
├── CosmosWidget/         # WidgetKit拡張
├── CosmosTests/
└── Config/
    ├── Config.xcconfig   # ← Git管理外
    └── Config.sample.xcconfig
```

## コーディング規約

- コメント・コミットメッセージは日本語。型名・変数名は英語
- 強制アンラップ（`!`）禁止
- マジックナンバー禁止。DesignSystemの定数を使う
- 1ファイル300行超で分割検討。Viewの`body`は50行以内
- エラーは握りつぶさない

## ビルド・テストコマンド

```bash
xcodebuild -project Cosmos.xcodeproj -scheme Cosmos \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' build

xcodebuild -project Cosmos.xcodeproj -scheme Cosmos \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' test
```

## APIキー・シークレット管理

- NASA APIキーは `Config/Config.xcconfig` に記述、Info.plist経由で読み込む
- `Config.xcconfig` は `.gitignore` に含める
- コード内にキーをハードコードしない

## APOD API仕様メモ（詳細はNotion「🔌 API仕様書」を参照）

- エンドポイント: `https://api.nasa.gov/planetary/apod`
- `media_type` が `"video"` の日があるため分岐必須
- `hdurl` はOptional
- レート制限: 登録済みキーで1時間1,000リクエスト。DEMO_KEYは1時間30・1日50リクエストまで

## 開発フェーズ

Notion「Codexタスク一覧」データベースで管理。Phase 1〜4の進捗はそちらを正とする。
