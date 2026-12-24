#!/bin/bash
# marimo（リアクティブPythonノートブック）セットアップスクリプト

set -e

# DOTFILES_DIR と ensure_uv などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== marimo セットアップ ==="

# uvが必要（install-python.sh でインストール済みのはずだが念のため確認）
ensure_uv

# marimoのインストール
if ! command -v marimo &> /dev/null; then
    echo "marimoをインストール中..."
    uv tool install marimo
else
    echo "marimo は既にインストールされています"
    echo "最新版に更新中..."
    # uv tool 以外で入れた marimo のときは更新できないが、失敗にはしない
    uv tool upgrade marimo || echo "ℹ️  uv tool で入れた marimo ではないので、更新はスキップします"
fi

echo ""
echo "✅ marimo のセットアップ完了"
marimo --version 2>/dev/null || echo "marimo: バージョン確認失敗（シェルの再起動が必要かもしれません）"
echo ""
echo "💡 使い方:"
echo "  - marimo edit notebook.py: ノートブックを編集"
echo "  - marimo edit: 新規ノートブックを作成"
echo "  - marimo run notebook.py: アプリとして実行"
echo "  - marimo tutorial intro: チュートリアルを起動"
