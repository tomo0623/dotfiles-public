#!/bin/bash
# Zellij（ターミナルマルチプレクサ）セットアップスクリプト

set -e

echo "=== Zellij セットアップ ==="

# Zellijのインストール
if ! command -v zellij &> /dev/null; then
    echo "Zellij をインストール中..."
    WORK_DIR=$(mktemp -d)
    curl -Lo "${WORK_DIR}/zellij.tar.gz" \
        "https://github.com/zellij-org/zellij/releases/latest/download/zellij-x86_64-unknown-linux-musl.tar.gz"
    tar xf "${WORK_DIR}/zellij.tar.gz" -C "${WORK_DIR}"
    sudo install "${WORK_DIR}/zellij" /usr/local/bin
    rm -rf "${WORK_DIR}"
else
    echo "Zellij は既にインストールされています"
fi

# 設定ファイルをシンボリックリンク
mkdir -p "$HOME/.config/zellij"
if [ -f "$HOME/dotfiles/zellij/config.kdl" ]; then
    ln -sf "$HOME/dotfiles/zellij/config.kdl" "$HOME/.config/zellij/config.kdl"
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
