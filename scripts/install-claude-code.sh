#!/bin/bash
# Claude Code セットアップスクリプト
#
#   bash install-claude-code.sh                本体を入れ、個人設定をリンクする（ホスト向け）
#   bash install-claude-code.sh --config-only  個人設定のリンクだけ（コンテナ向け）
#
# コンテナでは、本体はチームの devcontainer.json の Feature
# （ghcr.io/anthropics/devcontainer-features/claude-code）が入れる。
# dotfiles が受け持つのは個人設定（~/.claude/settings.json と ~/.claude/CLAUDE.md）だけ。

set -e

# DOTFILES_DIR・IN_CONTAINER と共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

CONFIG_ONLY=false
[ "$1" = "--config-only" ] && CONFIG_ONLY=true

echo "=== Claude Code セットアップ ==="

# --- 本体 ---
if [ "$CONFIG_ONLY" = true ]; then
    echo "本体のインストールはスキップします（--config-only）"
elif command -v claude &> /dev/null; then
    echo "Claude Code は既にインストールされています"
else
    # 公式のネイティブインストーラー。Node.js は不要で、~/.local/bin/claude に入り、自動で更新される。
    echo "Claude Codeをインストール中..."
    curl -fsSL https://claude.ai/install.sh | bash
fi

# --- 個人設定のリンク ---
# Claude Code が読むのは ~/.claude/settings.json と ~/.claude/CLAUDE.md。
# すでに実ファイルがある（自分で書いた設定がある）ときは、上書きせずに残す。
link_claude_file() {
    local name=$1 src="$DOTFILES_DIR/claude/$1" dst="$HOME/.claude/$1"
    [ -f "$src" ] || return 0
    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
        echo "ℹ️  $dst は既にあるので、そのまま残します（dotfiles で管理するなら、内容を $src に移してから削除して再実行）"
        return 0
    fi
    ln -sfn "$src" "$dst"
    echo "リンク: $dst -> $src"
}

if mkdir -p "$HOME/.claude" 2>/dev/null && [ -w "$HOME/.claude" ]; then
    link_claude_file settings.json
    link_claude_file CLAUDE.md
else
    # コンテナで ~/.claude が root 所有のボリュームになっていると、ここに来る
    echo "⚠️  $HOME/.claude に書き込めないので、設定のリンクをスキップします"
fi

echo ""
echo "✅ Claude Code のセットアップ完了"
if command -v claude &> /dev/null; then
    claude --version 2>/dev/null || echo "バージョン確認に失敗しましたが、インストールは完了しています"
    [ "$CONFIG_ONLY" = true ] || echo "初回は 'claude' を実行してサインインしてください"
fi
