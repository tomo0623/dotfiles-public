#!/bin/bash
# Atuin（シェル履歴管理）セットアップスクリプト

set -e

# DOTFILES_DIR・IN_CONTAINER・INSTALL_DIR と install_bin などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== Atuin セットアップ ==="

# Atuinのインストール
if ! command -v atuin &> /dev/null && [ ! -x "$HOME/.atuin/bin/atuin" ]; then
    echo "Atuinをインストール中..."
    # 公式の setup.atuin.sh は ~/.zshrc などにフックを書き足す。~/.zshrc は dotfiles へのリンクなので、
    # 書き足されるとリポジトリに差分が出る。そこでバイナリだけを入れるインストーラーを直接使う
    # （読み込みは zsh/common.zsh に書いてある）。入る場所は ~/.atuin/bin で、sudo は不要。
    curl --proto '=https' --tlsv1.2 -LsSf \
        https://github.com/atuinsh/atuin/releases/latest/download/atuin-installer.sh \
        | ATUIN_NO_MODIFY_PATH=1 INSTALLER_NO_MODIFY_PATH=1 sh
else
    echo "Atuin は既にインストールされています"
fi

# 設定ファイルのシンボリックリンク作成
if [ -f "$DOTFILES_DIR/.config/atuin/config.toml" ]; then
    echo "Atuin設定ファイルをリンク中..."
    mkdir -p "$HOME/.config/atuin"

    # 既存の設定をバックアップ
    if [ -f "$HOME/.config/atuin/config.toml" ] && [ ! -L "$HOME/.config/atuin/config.toml" ]; then
        echo "既存の設定をバックアップ中..."
        mv "$HOME/.config/atuin/config.toml" "$HOME/.config/atuin/config.toml.backup.$(date +%Y%m%d_%H%M%S)"
    fi

    ln -sf "$DOTFILES_DIR/.config/atuin/config.toml" "$HOME/.config/atuin/config.toml"
fi

echo ""
echo "✅ Atuin のセットアップ完了"
"$HOME/.atuin/bin/atuin" --version 2>/dev/null || atuin --version 2>/dev/null || echo "atuin: バージョン確認失敗（シェルの再起動が必要かもしれません）"
echo ""
echo "💡 使い方:"
echo "  - Ctrl+R: 履歴検索"
echo "  - atuin stats: 統計表示"
echo "  - atuin search <keyword>: キーワード検索"
echo "  - atuin import auto: これまでのシェル履歴を取り込む（初回だけ・任意）"
