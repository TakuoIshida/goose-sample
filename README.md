# Goose Sample - DDLとDMLを分けて管理

このプロジェクトは、GooseマイグレーションツールでDDL（Data Definition Language）とDML（Data Manipulation Language）を分けて管理するサンプルです。

## 概要

- **DDL**: テーブル作成、変更などのスキーマ定義
  - マイグレーションファイル: `migrations/ddl/`
  - バージョン管理テーブル: `goose_version_ddl`

- **DML**: データの挿入、更新などのデータ操作
  - マイグレーションファイル: `migrations/dml/`
  - バージョン管理テーブル: `goose_version_dml`

## 前提条件

- Docker & Docker Compose
- Go 1.21以上
- Make
- goose CLI

## Gooseのインストール

```bash
go install github.com/pressly/goose/v3/cmd/goose@latest
```

## セットアップ

### 1. 依存関係のインストール

```bash
go mod download
```

### 2. Dockerでデータベースを起動

```bash
make docker-up
```

MySQLはポート`5306`で起動します。

### 3. データベースの準備を待つ

```bash
make wait-db
```

### 4. マイグレーションを実行

```bash
# DDLとDMLの両方を実行
make migrate-all-up

# または個別に実行
make migrate-ddl-up  # DDLのみ
make migrate-dml-up  # DMLのみ
```

### ワンコマンドセットアップ

```bash
make setup
```

## 使い方

### マイグレーションの実行

```bash
# DDLマイグレーション
make migrate-ddl-up      # 適用
make migrate-ddl-down    # ロールバック
make migrate-ddl-status  # ステータス確認
make migrate-ddl-reset   # 全てリセット

# DMLマイグレーション
make migrate-dml-up      # 適用
make migrate-dml-down    # ロールバック
make migrate-dml-status  # ステータス確認
make migrate-dml-reset   # 全てリセット

# 両方のステータス確認
make migrate-all-status
```

### マイグレーションファイルの作成

```bash
# DDLマイグレーションファイルを作成
make migrate-ddl-create NAME=create_products_table

# DMLマイグレーションファイルを作成
make migrate-dml-create NAME=insert_initial_products
```

### データベース接続

```bash
make db-connect
```

パスワード: `goose_password`

### Dockerの操作

```bash
make docker-up     # コンテナ起動
make docker-down   # コンテナ停止
make docker-logs   # ログ表示
make docker-clean  # コンテナとボリュームを削除
```

## プロジェクト構造

```
.
├── docker-compose.yml           # MySQL設定
├── go.mod                       # Go依存関係
├── Makefile                     # 便利コマンド
├── README.md                    # このファイル
├── migrations/
│   ├── ddl/                    # DDLマイグレーション
│   │   └── 20231025000001_create_users_table.sql
│   └── dml/                    # DMLマイグレーション
│       └── 20231025000001_insert_initial_users.sql
└── init.sql                     # DB初期化スクリプト
```

## データベース設定

- **ホスト**: localhost
- **ポート**: 5306
- **データベース名**: goose_sample
- **ユーザー**: goose_user
- **パスワード**: goose_password

## マイグレーション管理の仕組み

gooseの`-table`オプションを使用することで、DDLとDMLのバージョン管理を独立して行えます：

```bash
# DDL用
goose -dir migrations/ddl -table goose_version_ddl mysql "DSN" up

# DML用
goose -dir migrations/dml -table goose_version_dml mysql "DSN" up
```

これにより以下の利点があります：
- スキーマ変更とデータ投入を独立して管理
- DDLのみ本番適用、DMLは環境ごとに制御可能
- ロールバック時の制御が容易

## クリーンアップ

```bash
make clean
```

## トラブルシューティング

### ポート5306が既に使用されている

```bash
lsof -i :5306
```

使用中のプロセスを停止するか、docker-compose.ymlのポート番号を変更してください。

### マイグレーションエラー

```bash
# ステータスを確認
make migrate-all-status

# 必要に応じてリセット
make migrate-all-reset
```

## ヘルプ

```bash
make help
```

