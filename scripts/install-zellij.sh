#!/bin/bash
# Zellij（ターミナルマルチプレクサ）セットアップスクリプト

set -e

# DOTFILES_DIR・IN_CONTAINER・INSTALL_DIR と install_bin などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== Zellij セットアップ ==="

# Zellijのインストール
if ! command -v zellij &> /dev/null; then
    require_install_dir Zellij
    echo "Zellij をインストール中..."
    WORK_DIR=$(mktemp -d)
    curl -fLo "${WORK_DIR}/zellij.tar.gz" \
        "https://github.com/zellij-org/zellij/releases/latest/download/zellij-x86_64-unknown-linux-musl.tar.gz"
    tar xf "${WORK_DIR}/zellij.tar.gz" -C "${WORK_DIR}"
    install_bin "${WORK_DIR}/zellij"
    rm -rf "${WORK_DIR}"
else
    echo "Zellij は既にインストールされています"
fi

# 管理者が共有のバイナリだけを入れているときは、ここまで（設定のリンクは各ユーザーの install.sh が張る）
bin_only && exit 0

# 設定ファイルをシンボリックリンク
mkdir -p "$HOME/.config/zellij"
if [ -f "$DOTFILES_DIR/zellij/config.kdl" ]; then
    ln -sf "$DOTFILES_DIR/zellij/config.kdl" "$HOME/.config/zellij/config.kdl"
    echo "zellij config.kdl をリンクしました"
fi

echo ""
echo "✅ Zellij のセットアップ完了"
zellij --version 2>/dev/null || echo "zellij: バージョン確認失敗"
echo ""
echo "💡 使い方:"
echo "  - zellij: 新しいセッションを開始"
echo "  - zellij attach: 既存セッションにアタッチ"
echo "  - Ctrl+p: ペインモード（分割など）"
echo "  - Ctrl+t: タブモード"
echo "  - Ctrl+n: 新しいペイン"
