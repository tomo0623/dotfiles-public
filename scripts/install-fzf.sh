#!/bin/bash
# fzf（ファジーファインダー）セットアップスクリプト

set -e

echo "=== fzf セットアップ ==="

# fzfのインストール
if [ ! -d "$HOME/.fzf" ]; then
    echo "fzfをインストール中..."
    git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
    ~/.fzf/install --all --no-bash --no-fish
else
    echo "fzf は既にインストールされています"
fi

echo ""
echo "✅ fzf のセットアップ完了"
fzf --version 2>/dev/null || echo "fzf: バージョン確認失敗（シェルの再起動が必要かもしれません）"
echo ""
echo "💡 使い方:"
echo "  - Ctrl+R: コマンド履歴をファジー検索"
echo "  - Ctrl+T: ファイルをファジー検索"
echo "  - Alt+C: ディレクトリをファジー検索してcd"
echo "  - zi: zoxideと組み合わせて対話的にディレクトリ選択"
echo ""
echo "例:"
echo "  git log | fzf    # コミット履歴を検索"
echo "  ls | fzf         # ファイルリストを検索"
