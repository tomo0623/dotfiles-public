#!/bin/bash
# Typst（モダン組版システム）セットアップスクリプト

set -e

# DOTFILES_DIR・IN_CONTAINER・INSTALL_DIR と install_bin などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== Typst セットアップ ==="

# Typstのインストール
if ! command -v typst &> /dev/null; then
    echo "Typst をインストール中..."
    WORK_DIR=$(mktemp -d)
    curl -Lo "${WORK_DIR}/typst.tar.xz" \
        "https://github.com/typst/typst/releases/latest/download/typst-x86_64-unknown-linux-musl.tar.xz"
    tar xf "${WORK_DIR}/typst.tar.xz" -C "${WORK_DIR}"
    install_bin "${WORK_DIR}/typst-x86_64-unknown-linux-musl/typst"
    rm -rf "${WORK_DIR}"
else
    echo "Typst は既にインストールされています"
fi

echo ""
echo "✅ Typst のセットアップ完了"
typst --version 2>/dev/null || echo "typst: バージョン確認失敗"
echo ""
echo "💡 使い方:"
echo "  - typst compile document.typ: PDFにコンパイル"
echo "  - typst compile document.typ --open: コンパイル後にPDFを開く"
echo "  - typst watch document.typ: 変更を監視して自動コンパイル"
echo "  - typst init @preview/charged-ieee: テンプレートから新規作成"
