#!/bin/bash
# marimo（リアクティブPythonノートブック）セットアップスクリプト

set -e

echo "=== marimo セットアップ ==="

# uvが必要（install-python.sh でインストール済みのはずだが念のため確認）
if ! command -v uv &> /dev/null; then
    echo "uvをインストール中..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    source "$HOME/.local/bin/env"
fi

# marimoのインストール
if ! command -v marimo &> /dev/null; then
    echo "marimoをインストール中..."
    uv tool install marimo
else
    echo "marimo は既にインストールされています"
    echo "最新版に更新中..."
    uv tool upgrade marimo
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
