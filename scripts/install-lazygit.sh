#!/bin/bash
# lazygit セットアップスクリプト

set -e

# DOTFILES_DIR・IN_CONTAINER・INSTALL_DIR と install_bin などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== lazygit セットアップ ==="

# lazygitのインストール
if ! command -v lazygit &> /dev/null; then
    echo "lazygitをインストール中..."
    LAZYGIT_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" \
        | grep -Po '"tag_name": "v\K[^"]*')

    if [ -z "$LAZYGIT_VERSION" ]; then
        echo "⚠️  バージョン取得失敗。デフォルトバージョンを使用します..."
        LAZYGIT_VERSION="0.44.1"
    fi

    echo "バージョン: ${LAZYGIT_VERSION}"
    WORK_DIR=$(mktemp -d)
    curl -Lo "${WORK_DIR}/lazygit.tar.gz" \
        "https://github.com/jesseduffield/lazygit/releases/download/v${LAZYGIT_VERSION}/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz"
    tar xf "${WORK_DIR}/lazygit.tar.gz" -C "${WORK_DIR}" lazygit
    install_bin "${WORK_DIR}/lazygit"
    rm -rf "${WORK_DIR}"
else
    echo "lazygit は既にインストールされています"
fi

# 設定ファイルをシンボリックリンク
mkdir -p "$HOME/.config/lazygit"
if [ -f "$DOTFILES_DIR/lazygit/config.yml" ]; then
    ln -sf "$DOTFILES_DIR/lazygit/config.yml" "$HOME/.config/lazygit/config.yml"
    echo "lazygit config.yml をリンクしました"
fi

echo ""
echo "✅ lazygit のセットアップ完了"
lazygit --version 2>/dev/null || echo "lazygit: バージョン確認失敗"
echo ""
echo "💡 使い方:"
echo "  - lg: lazygit を起動（エイリアス）"
echo "  - リポジトリ内で lazygit を実行"
