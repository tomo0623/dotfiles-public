#!/bin/bash
# Starship プロンプトセットアップスクリプト

set -e

# DOTFILES_DIR・IN_CONTAINER・INSTALL_DIR と install_bin などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== Starship セットアップ ==="

# Starshipのインストール
if ! command -v starship &> /dev/null; then
    echo "Starshipをインストール中..."
    # INSTALL_DIR に書き込めるとき（コンテナの ~/.local/bin など）は、そこへ sudo なしで入れる。
    # 書き込めないとき（ホストの /usr/local/bin）は、公式インストーラーが sudo で入れる。
    mkdir -p "$INSTALL_DIR" 2>/dev/null || true
    if [ -w "$INSTALL_DIR" ]; then
        curl -sS https://starship.rs/install.sh | sh -s -- --yes --bin-dir "$INSTALL_DIR"
    else
        curl -sS https://starship.rs/install.sh | sh -s -- --yes
    fi
else
    echo "Starship は既にインストールされています"
fi

# 設定ファイルをシンボリックリンク
mkdir -p "$HOME/.config"
if [ -f "$DOTFILES_DIR/starship/starship.toml" ]; then
    ln -sf "$DOTFILES_DIR/starship/starship.toml" "$HOME/.config/starship.toml"
    echo "starship.toml をリンクしました"
fi

echo ""
echo "✅ Starship のセットアップ完了"
starship --version 2>/dev/null || echo "starship: バージョン確認失敗（シェルの再起動が必要かもしれません）"
echo ""
echo "注意: zshrc で ZSH_THEME=\"\" を設定し、oh-my-zshの後に"
echo "  eval \"\$(starship init zsh)\" を追加してください（install-all.sh 実行時は自動設定済み）"
echo ""
echo "💡 設定ファイル: ~/.config/starship.toml"
