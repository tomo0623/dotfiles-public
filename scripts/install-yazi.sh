#!/bin/bash
# Yazi（ターミナルファイルマネージャ）セットアップスクリプト

set -e

echo "=== Yazi セットアップ ==="

# Yaziのインストール
if ! command -v yazi &> /dev/null; then
    echo "Yazi をインストール中..."
    if ! command -v unzip &> /dev/null; then
        sudo apt-get install -y unzip
    fi
    WORK_DIR=$(mktemp -d)
    curl -Lo "${WORK_DIR}/yazi.zip" \
        "https://github.com/sxyazi/yazi/releases/latest/download/yazi-x86_64-unknown-linux-musl.zip"
    unzip -q "${WORK_DIR}/yazi.zip" -d "${WORK_DIR}"
    sudo install "${WORK_DIR}/yazi-x86_64-unknown-linux-musl/yazi" /usr/local/bin
    sudo install "${WORK_DIR}/yazi-x86_64-unknown-linux-musl/ya" /usr/local/bin
    rm -rf "${WORK_DIR}"
else
    echo "Yazi は既にインストールされています"
fi

# 推奨依存ツールの確認
echo "依存ツールを確認中..."
if ! command -v file &> /dev/null; then
    sudo apt-get install -y file
fi

# オプションの依存ツール（プレビュー機能向上）
for tool in ffmpegthumbnailer unar jq poppler-utils imagemagick; do
    if ! dpkg -l "$tool" &>/dev/null 2>&1; then
        echo "  オプションツール $tool をインストール中..."
        sudo apt-get install -y "$tool" 2>/dev/null || echo "  ⚠️  $tool のインストールをスキップ"
    fi
done

# 設定ファイルをシンボリックリンク
mkdir -p "$HOME/.config/yazi"
if [ -f "$HOME/dotfiles/yazi/yazi.toml" ]; then
    ln -sf "$HOME/dotfiles/yazi/yazi.toml" "$HOME/.config/yazi/yazi.toml"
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
