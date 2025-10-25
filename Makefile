.PHONY: help
help: ## ヘルプを表示
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'

# Docker操作
.PHONY: docker-up
docker-up: ## Dockerコンテナを起動
	docker-compose up -d

.PHONY: docker-down
docker-down: ## Dockerコンテナを停止
	docker-compose down

.PHONY: docker-logs
docker-logs: ## Dockerログを表示
	docker-compose logs -f mysql

.PHONY: docker-clean
docker-clean: ## Dockerコンテナとボリュームを削除
	docker-compose down -v

# データベース接続設定
DB_HOST=127.0.0.1
DB_PORT=5306
DB_USER=goose_user
DB_PASSWORD=goose_password
DB_NAME=goose_sample
DB_DSN="$(DB_USER):$(DB_PASSWORD)@tcp($(DB_HOST):$(DB_PORT))/$(DB_NAME)?parseTime=true"

# DDLマイグレーション
.PHONY: migrate-ddl-up
migrate-ddl-up: ## DDLマイグレーションを実行（up）
	goose -dir migrations/ddl -table goose_version_ddl mysql $(DB_DSN) up

.PHONY: migrate-ddl-down
migrate-ddl-down: ## DDLマイグレーションをロールバック（down）
	goose -dir migrations/ddl -table goose_version_ddl mysql $(DB_DSN) down

.PHONY: migrate-ddl-status
migrate-ddl-status: ## DDLマイグレーションのステータスを表示
	goose -dir migrations/ddl -table goose_version_ddl mysql $(DB_DSN) status

.PHONY: migrate-ddl-create
migrate-ddl-create: ## DDLマイグレーションファイルを作成（使用例: make migrate-ddl-create NAME=create_products_table）
	@if [ -z "$(NAME)" ]; then \
		echo "Error: NAME is required. Usage: make migrate-ddl-create NAME=create_users_table"; \
		exit 1; \
	fi
	goose -dir migrations/ddl create $(NAME) sql

.PHONY: migrate-ddl-reset
migrate-ddl-reset: ## DDLマイグレーションを全てリセット
	goose -dir migrations/ddl -table goose_version_ddl mysql $(DB_DSN) reset

# DMLマイグレーション
.PHONY: migrate-dml-up
migrate-dml-up: ## DMLマイグレーションを実行（up）
	goose -dir migrations/dml -table goose_version_dml mysql $(DB_DSN) up

.PHONY: migrate-dml-down
migrate-dml-down: ## DMLマイグレーションをロールバック（down）
	goose -dir migrations/dml -table goose_version_dml mysql $(DB_DSN) down

.PHONY: migrate-dml-status
migrate-dml-status: ## DMLマイグレーションのステータスを表示
	goose -dir migrations/dml -table goose_version_dml mysql $(DB_DSN) status

.PHONY: migrate-dml-create
migrate-dml-create: ## DMLマイグレーションファイルを作成（使用例: make migrate-dml-create NAME=insert_initial_users）
	@if [ -z "$(NAME)" ]; then \
		echo "Error: NAME is required. Usage: make migrate-dml-create NAME=insert_initial_users"; \
		exit 1; \
	fi
	goose -dir migrations/dml create $(NAME) sql

.PHONY: migrate-dml-reset
migrate-dml-reset: ## DMLマイグレーションを全てリセット
	goose -dir migrations/dml -table goose_version_dml mysql $(DB_DSN) reset

# 全マイグレーション操作
.PHONY: migrate-all-up
migrate-all-up: migrate-ddl-up migrate-dml-up ## DDLとDMLの両方のマイグレーションを実行

.PHONY: migrate-all-status
migrate-all-status: ## DDLとDMLの両方のステータスを表示
	@echo "=== DDL Migration Status ==="
	@$(MAKE) migrate-ddl-status
	@echo ""
	@echo "=== DML Migration Status ==="
	@$(MAKE) migrate-dml-status

.PHONY: migrate-all-reset
migrate-all-reset: migrate-dml-reset migrate-ddl-reset ## DDLとDMLの両方をリセット（DMLを先にリセット）

# データベース接続確認
.PHONY: db-connect
db-connect: ## MySQLに接続
	mysql -h $(DB_HOST) -P $(DB_PORT) -u $(DB_USER) -p$(DB_PASSWORD) $(DB_NAME)

# セットアップ
.PHONY: setup
setup: docker-up wait-db migrate-all-up ## プロジェクトのセットアップ（Docker起動 + マイグレーション実行）

.PHONY: wait-db
wait-db: ## データベースの起動を待機
	@echo "Waiting for MySQL to be ready..."
	@until docker exec goose-sample-mysql mysqladmin ping -h localhost -u root -prootpassword --silent; do \
		sleep 1; \
	done
	@echo "MySQL is ready!"

# クリーンアップ
.PHONY: clean
clean: docker-clean ## 全てをクリーンアップ

