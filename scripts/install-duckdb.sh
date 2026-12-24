#!/bin/bash
# DuckDB（高速インプロセス分析DB）セットアップスクリプト

set -e

# DOTFILES_DIR・IN_CONTAINER・INSTALL_DIR と install_bin などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== DuckDB セットアップ ==="

# DuckDB CLIのインストール
if ! command -v duckdb &> /dev/null; then
    require_install_dir DuckDB
    echo "DuckDB CLI をインストール中..."
    WORK_DIR=$(mktemp -d)
    # 配布ファイルは duckdb-cli-linux-<arch>.tar.gz（以前の duckdb_cli-linux-amd64.zip は無くなった）
    case "$(uname -m)" in
        aarch64 | arm64) DUCKDB_ARCH=arm64 ;;
        *)               DUCKDB_ARCH=amd64 ;;
    esac
    curl -fLo "${WORK_DIR}/duckdb.tar.gz" \
        "https://github.com/duckdb/duckdb/releases/latest/download/duckdb-cli-linux-${DUCKDB_ARCH}.tar.gz"
    tar xf "${WORK_DIR}/duckdb.tar.gz" -C "${WORK_DIR}"
    install_bin "${WORK_DIR}/duckdb"
    rm -rf "${WORK_DIR}"
else
    echo "DuckDB は既にインストールされています"
fi

# 管理者が共有のバイナリだけを入れているときは、ここまで（設定のリンクは各ユーザーの install.sh が張る）
bin_only && exit 0

# Python拡張のインストール（pipxではなくuvで仮想環境内に入れることを推奨）
echo ""
echo "📌 Python から DuckDB を使う場合:"
echo "  仮想環境内で: uv pip install duckdb"

echo ""
echo "✅ DuckDB のセットアップ完了"
duckdb --version 2>/dev/null || echo "duckdb: バージョン確認失敗"
echo ""
echo "💡 使い方:"
echo "  - duckdb: インタラクティブシェルを起動"
echo "  - duckdb mydb.duckdb: データベースファイルを開く"
echo "  - duckdb -c \"SELECT * FROM 'data.csv'\": CSVを直接クエリ"
echo "  - duckdb -c \"SELECT * FROM 'data.parquet'\": Parquetも直接クエリ"
