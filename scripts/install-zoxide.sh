#!/bin/bash
# Zoxide（スマートなcdコマンド）セットアップスクリプト

set -e

# DOTFILES_DIR・IN_CONTAINER・INSTALL_DIR と install_bin などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== Zoxide セットアップ ==="

# fzfのインストール（ziコマンドに必要）
SCRIPTS_DIR="$DOTFILES_DIR/scripts"
if ! command -v fzf &> /dev/null && [ ! -x "$HOME/.fzf/bin/fzf" ]; then
    echo "fzfをインストール中（ziコマンドに必要）..."
    if [ -f "$SCRIPTS_DIR/install-fzf.sh" ]; then
        bash "$SCRIPTS_DIR/install-fzf.sh"
    else
        echo "⚠️  警告: fzfがインストールされていません。ziコマンドを使うには別途fzfをインストールしてください"
    fi
fi

# Zoxideのインストール
if ! command -v zoxide &> /dev/null; then
    echo "Zoxideをインストール中..."
    curl -sS https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | bash
else
    echo "Zoxide は既にインストールされています"
fi

echo ""
echo "✅ Zoxide のセットアップ完了"
zoxide --version 2>/dev/null || echo "zoxide: バージョン確認失敗（シェルの再起動が必要かもしれません）"
echo ""
echo "💡 使い方:"
echo "  - z <directory>: ディレクトリにジャンプ（頻繁に使う場所を学習）"
echo "  - zi: インタラクティブ検索"
echo "  - z -: 前のディレクトリに戻る"
echo ""
echo "例:"
echo "  z dotfiles  # ~/dotfiles にジャンプ"
echo "  z doc       # 最近使った*doc*を含むディレクトリにジャンプ"
echo "  zi          # fzfで選択"
