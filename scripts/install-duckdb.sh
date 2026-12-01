#!/bin/bash
# DuckDB（高速インプロセス分析DB）セットアップスクリプト

set -e

echo "=== DuckDB セットアップ ==="

# DuckDB CLIのインストール
if ! command -v duckdb &> /dev/null; then
    echo "DuckDB CLI をインストール中..."
    if ! command -v unzip &> /dev/null; then
        sudo apt-get install -y unzip
    fi
    WORK_DIR=$(mktemp -d)
    curl -Lo "${WORK_DIR}/duckdb.zip" \
        "https://github.com/duckdb/duckdb/releases/latest/download/duckdb_cli-linux-amd64.zip"
    unzip -q "${WORK_DIR}/duckdb.zip" -d "${WORK_DIR}"
    sudo install "${WORK_DIR}/duckdb" /usr/local/bin
    rm -rf "${WORK_DIR}"
else
    echo "DuckDB は既にインストールされています"
fi

# Python拡張のインストール（pipxではなくuvで仮想環境内に入れることを推奨）
echo ""
echo "📌 Python から DuckDB を使う場合:"
echo "  仮想環境内で: uv pip install duckdb"
echo "  または:       pip install duckdb"

echo ""
echo "✅ DuckDB のセットアップ完了"
duckdb --version 2>/dev/null || echo "duckdb: バージョン確認失敗"
echo ""
echo "💡 使い方:"
echo "  - duckdb: インタラクティブシェルを起動"
echo "  - duckdb mydb.duckdb: データベースファイルを開く"
echo "  - duckdb -c \"SELECT * FROM 'data.csv'\": CSVを直接クエリ"
echo "  - duckdb -c \"SELECT * FROM 'data.parquet'\": Parquetも直接クエリ"
