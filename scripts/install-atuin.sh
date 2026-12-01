#!/bin/bash
# Atuin（シェル履歴管理）セットアップスクリプト

set -e

echo "=== Atuin セットアップ ==="

# Atuinのインストール
if ! command -v atuin &> /dev/null; then
    echo "Atuinをインストール中..."
    bash <(curl --proto '=https' --tlsv1.2 -sSf https://setup.atuin.sh)
else
    echo "Atuin は既にインストールされています"
fi

# 設定ファイルのシンボリックリンク作成
if [ -f "$HOME/dotfiles/.config/atuin/config.toml" ]; then
    echo "Atuin設定ファイルをリンク中..."
    mkdir -p "$HOME/.config/atuin"

    # 既存の設定をバックアップ
    if [ -f "$HOME/.config/atuin/config.toml" ] && [ ! -L "$HOME/.config/atuin/config.toml" ]; then
        echo "既存の設定をバックアップ中..."
        mv "$HOME/.config/atuin/config.toml" "$HOME/.config/atuin/config.toml.backup.$(date +%Y%m%d_%H%M%S)"
    fi

    ln -sf "$HOME/dotfiles/.config/atuin/config.toml" "$HOME/.config/atuin/config.toml"
fi

echo ""
echo "✅ Atuin のセットアップ完了"
atuin --version 2>/dev/null || echo "atuin: バージョン確認失敗（シェルの再起動が必要かもしれません）"
echo ""
echo "💡 使い方:"
echo "  - Ctrl+R: 履歴検索"
echo "  - atuin stats: 統計表示"
echo "  - atuin search <keyword>: キーワード検索"
