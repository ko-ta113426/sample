# λ TODO App — Haskell + Scotty

Haskell の **Scotty** フレームワークで構築したシンプルな TODO Web アプリケーションです。

## 技術スタック

| レイヤー | 技術 |
|---|---|
| 言語 | Haskell (GHC 9.10.3) |
| Web フレームワーク | [Scotty](https://hackage.haskell.org/package/scotty) |
| ビルドツール | [Stack](https://docs.haskellstack.org/) |
| データ永続化 | インメモリ (STM `TVar`) |
| フロントエンド | Vanilla HTML / CSS / JavaScript |

## 機能

- ✅ TODO の一覧表示
- ➕ TODO の追加
- ✏️ TODO のタイトル編集
- ☑️ 完了 / 未完了のトグル
- 🗑️ TODO の削除
- 🧹 完了済み TODO の一括削除
- 🔍 すべて / 未完了 / 完了済みのフィルター

## プロジェクト構成

```
todo-app/
├── src/
│   ├── Main.hs       # エントリポイント
│   ├── Api.hs        # Scotty ルーティング / REST API
│   ├── Storage.hs    # STM ベースのインメモリストレージ
│   └── Types.hs      # データ型定義 (TodoItem, Status, ...)
├── static/
│   └── index.html    # フロントエンド (SPA)
├── todo-app.cabal
└── stack.yaml
```

## API エンドポイント

| Method | Path | 説明 |
|---|---|---|
| `GET` | `/api/todos` | 全 TODO 取得 |
| `POST` | `/api/todos` | TODO 作成 |
| `PUT` | `/api/todos/:id` | TODO 更新 (タイトル / ステータス) |
| `PATCH` | `/api/todos/:id/toggle` | 完了状態をトグル |
| `DELETE` | `/api/todos/:id` | TODO 削除 |

## セットアップ & 実行

### 必要なもの

- [Stack](https://docs.haskellstack.org/en/stable/install_and_upgrade/) がインストールされていること

### ビルドと起動

```bash
cd todo-app

# 初回ビルド（GHC + 依存パッケージのダウンロードに数分かかります）
stack build

# 起動（デフォルトポート: 3000）
stack exec todo-app

# ポートを変更したい場合
PORT=8080 stack exec todo-app
```

ブラウザで [http://localhost:3000](http://localhost:3000) を開いてください。

## ライセンス

BSD-3-Clause
