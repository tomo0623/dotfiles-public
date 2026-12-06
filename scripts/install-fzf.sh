#!/bin/bash
# fzf（ファジーファインダー）セットアップスクリプト

set -e

# DOTFILES_DIR・IN_CONTAINER・INSTALL_DIR と install_bin などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== fzf セットアップ ==="

# fzfのインストール
if [ ! -d "$HOME/.fzf" ]; then
    echo "fzfをインストール中..."
    git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
    # --no-update-rc: ~/.zshrc を書き換えさせない（~/.zshrc は dotfiles へのリンクなので、
    # 書き換えるとリポジトリに差分が出る。~/.fzf.zsh の読み込みは zsh/common.zsh に書いてある）
    ~/.fzf/install --key-bindings --completion --no-update-rc --no-bash --no-fish
else
    echo "fzf は既にインストールされています"
fi

echo ""
echo "✅ fzf のセットアップ完了"
"$HOME/.fzf/bin/fzf" --version 2>/dev/null || echo "fzf: バージョン確認失敗（シェルの再起動が必要かもしれません）"
echo ""
echo "💡 使い方:"
echo "  - Ctrl+F: コマンド履歴をファジー検索（Ctrl+R は Atuin が使う）"
echo "  - Ctrl+T: ファイルをファジー検索"
echo "  - Alt+C: ディレクトリをファジー検索してcd"
echo "  - zi: zoxideと組み合わせて対話的にディレクトリ選択"
echo ""
echo "例:"
echo "  git log | fzf    # コミット履歴を検索"
echo "  ls | fzf         # ファイルリストを検索"
