#!/bin/bash
# Claude Code セットアップスクリプト

set -e

echo "=== Claude Code セットアップ ==="

# nvmをロード
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# Node.jsが必要
if ! command -v node &> /dev/null; then
    echo "⚠️  Node.jsが見つかりません。先にNode.jsをインストールしてください"
    echo "実行: ./install-node.sh"
    exit 1
fi

# Claude Codeのインストール
if ! command -v claude &> /dev/null; then
    echo "Claude Codeをインストール中..."
    npm install -g @anthropic-ai/claude-code
else
    echo "Claude Code は既にインストールされています"
fi

# 設定ディレクトリの作成
mkdir -p "$HOME/.config/claude-code"

# Claude Code設定ファイル（もしあれば）をコピー
if [ -f "$HOME/dotfiles/claude-code/config.json" ]; then
    cp "$HOME/dotfiles/claude-code/config.json" "$HOME/.config/claude-code/config.json"
fi

echo ""
echo "✅ Claude Code のセットアップ完了"

# バージョン確認（失敗しても続行）
if command -v claude &> /dev/null; then
    claude --version 2>/dev/null || echo "バージョン確認に失敗しましたが、インストールは完了しています"
fi

echo ""
echo "セットアップ方法："
echo "1. Anthropicのウェブサイトでアカウント作成"
echo "2. 'claude' コマンドでログイン"
