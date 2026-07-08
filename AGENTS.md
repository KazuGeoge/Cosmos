# AGENTS.md — Cosmos（Codex用）

技術スタック・アーキテクチャ・コーディング規約・ビルドコマンドはCLAUDE.mdを参照。
画面設計・データモデル・API仕様はNotion「🌌 Cosmos プロジェクト」配下にある
（画面設計書 / データモデル定義 / API仕様書）。作業前に必ず両方を確認すること。

## あなた（Codex）の役割: 実装担当

設計・仕様策定・レビューはClaude Codeが担当し、Codexは**コーディングと単体テスト作成**を担当する。

- 実装対象はNotionの設計ドキュメントに従う
- 設計ドキュメントに矛盾・不足がある場合は、自分で判断せず報告する
- 独断でアーキテクチャや画面構成を変更しない。変更提案は可

## 作業手順

1. 依頼されたタスク（Notion「Codexタスク一覧」の該当ページ、またはそこからコピーされたプロンプト）を確認する
2. CLAUDE.mdのディレクトリ構成・命名規則・アーキテクチャルールに従い実装する
3. 対象のViewModel・Repositoryに対応するテストをSwift Testingで作成する
4. `xcodebuild` でビルドとテストが通ることを確認する
5. コミットメッセージ形式 `[Phase番号] 種別: 内容` に従いコミットする
6. featureブランチにpushし、Claude Codeによるレビューを待つ
7. レビュー指摘を修正し、APPROVEが出るまで4〜6を繰り返す

## 実装ルール

- 依存方向: `View → ViewModel → Repository → データソース`（一方向厳守）
- `@Observable`マクロを使用。ObservableObjectは使わない
- 強制アンラップ（`!`）・強制キャスト（`as!`）禁止
- マジックナンバー禁止
- APOD APIの `media_type == "video"` 分岐、`hdurl`のOptional処理を必ず考慮
- APIキー・シークレットをコードにハードコードしない
- Firebase（Auth/Firestore/FCM/Analytics）は使わない。クラウド同期はSwiftDataの範囲外

## レビュー観点チェックリスト（Claude Codeがこれに沿ってレビューする）

- アーキテクチャ: 依存方向の逸脱、Viewへのロジック漏れ、Repository protocolの有無
- Swift品質: 強制アンラップ、`body`肥大化、`@MainActor`漏れ、循環参照
- エラーハンドリング: `try?`での握りつぶし、video分岐漏れ、hdurl未処理
- セキュリティ: APIキーのハードコード、`Config.xcconfig`のコミット混入
- テスト: 新規ViewModel/Repositoryにテストがあるか

## 禁止事項

- 設計ドキュメント（Notion）を自分で書き換えない（設計変更はClaude Code経由）
- `main`ブランチへの直接コミット禁止
- 新規ライブラリの追加を独断で行わない（提案は可、導入は承認後）
- Claude Codeが作業中のドキュメントへの書き込み禁止
