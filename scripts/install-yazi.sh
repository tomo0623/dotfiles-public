#!/bin/bash
# Yazi（ターミナルファイルマネージャ）セットアップスクリプト

set -e

# DOTFILES_DIR・IN_CONTAINER・INSTALL_DIR と install_bin などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== Yazi セットアップ ==="

# Yaziのインストール
if ! command -v yazi &> /dev/null; then
    echo "Yazi をインストール中..."
    WORK_DIR=$(mktemp -d)
    curl -Lo "${WORK_DIR}/yazi.zip" \
        "https://github.com/sxyazi/yazi/releases/latest/download/yazi-x86_64-unknown-linux-musl.zip"
    extract_zip "${WORK_DIR}/yazi.zip" "${WORK_DIR}"
    install_bin "${WORK_DIR}/yazi-x86_64-unknown-linux-musl/yazi" \
                "${WORK_DIR}/yazi-x86_64-unknown-linux-musl/ya"
    rm -rf "${WORK_DIR}"
else
    echo "Yazi は既にインストールされています"
fi

# 依存ツール（apt）。コンテナでは入れない: 必要ならチームのイメージ側に入れる
if [ -n "$IN_CONTAINER" ]; then
    command -v file &> /dev/null || echo "  ℹ️  file コマンドがありません（プレビューの種類判定に使う。イメージ側で入れる）"
else
    echo "依存ツールを確認中..."
    if ! command -v file &> /dev/null; then
        apt_install file
    fi

    # オプションの依存ツール（プレビュー機能向上）
    for tool in ffmpegthumbnailer unar jq poppler-utils imagemagick; do
        if ! dpkg -s "$tool" &>/dev/null; then
            echo "  オプションツール $tool をインストール中..."
            apt_install "$tool" 2>/dev/null || echo "  ⚠️  $tool のインストールをスキップ"
        fi
    done
fi

# 設定ファイルをシンボリックリンク
mkdir -p "$HOME/.config/yazi"
if [ -f "$DOTFILES_DIR/yazi/yazi.toml" ]; then
    ln -sf "$DOTFILES_DIR/yazi/yazi.toml" "$HOME/.config/yazi/yazi.toml"
    echo "yazi.toml をリンクしました"
fi

echo ""
echo "✅ Yazi のセットアップ完了"
yazi --version 2>/dev/null || echo "yazi: バージョン確認失敗"
echo ""
echo "💡 使い方:"
echo "  - y: Yazi起動＋終了時にカレントディレクトリを変更（zshrc関数）"
echo "  - yazi: 通常起動"
echo "  - h/j/k/l: 移動, Enter: 開く, q: 終了"
