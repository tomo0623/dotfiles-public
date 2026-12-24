#!/bin/bash
# Yazi（ターミナルファイルマネージャ）セットアップスクリプト

set -e

# DOTFILES_DIR・IN_CONTAINER・INSTALL_DIR と install_bin などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== Yazi セットアップ ==="

# Yaziのインストール
if ! command -v yazi &> /dev/null; then
    require_install_dir Yazi
    # Yazi の配布は zip だけ。展開には unzip か python3 のどちらかが要る
    if ! command -v unzip &> /dev/null && ! command -v python3 &> /dev/null; then
        echo "⏸  Yazi: zip を展開する unzip がありません。管理者に base グループ（unzip）を入れてもらってから、もう一度実行してください"
        exit "$EXIT_PENDING"
    fi
    echo "Yazi をインストール中..."
    WORK_DIR=$(mktemp -d)
    curl -fLo "${WORK_DIR}/yazi.zip" \
        "https://github.com/sxyazi/yazi/releases/latest/download/yazi-x86_64-unknown-linux-musl.zip"
    extract_zip "${WORK_DIR}/yazi.zip" "${WORK_DIR}"
    install_bin "${WORK_DIR}/yazi-x86_64-unknown-linux-musl/yazi" \
                "${WORK_DIR}/yazi-x86_64-unknown-linux-musl/ya"
    rm -rf "${WORK_DIR}"
else
    echo "Yazi は既にインストールされています"
fi

# 管理者が共有のバイナリだけを入れているときは、ここまで（設定のリンクは各ユーザーの install.sh が張る）
bin_only && exit 0

# 依存ツール（apt）: file（プレビューの種類判定。base グループ）と、プレビューを助けるツール（extras グループ）。
# どれも無くても Yazi は動く。管理者なら入れる。そうでなければ知らせるだけ。
# コンテナでは入れない: 必要ならチームのイメージ側に入れる
if [ -n "$IN_CONTAINER" ]; then
    command -v file &> /dev/null || echo "  ℹ️  file コマンドがありません（プレビューの種類判定に使う。イメージ側で入れる）"
else
    echo "依存ツールを確認中..."
    ensure_system_groups extras \
        || echo "  ℹ️  プレビュー用のツールの一部が不足しています（Yazi 本体は使えます）"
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
