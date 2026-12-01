#!/bin/bash
# Starship プロンプトセットアップスクリプト

set -e

echo "=== Starship セットアップ ==="

# Starshipのインストール
if ! command -v starship &> /dev/null; then
    echo "Starshipをインストール中..."
    curl -sS https://starship.rs/install.sh | sh -s -- --yes
else
    echo "Starship は既にインストールされています"
fi

# 設定ファイルをシンボリックリンク
mkdir -p "$HOME/.config"
if [ -f "$HOME/dotfiles/starship/starship.toml" ]; then
    ln -sf "$HOME/dotfiles/starship/starship.toml" "$HOME/.config/starship.toml"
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
