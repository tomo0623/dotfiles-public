#!/bin/bash
# すべてのツールを一括インストール
#
# 使い方:
#   bash install-all.sh            # AI Tools（Claude Code）を除く
#   bash install-all.sh --with-ai  # AI Tools も含める
#
# 途中のスクリプトが失敗しても残りのインストールを続け、
# 最後に失敗したものを一覧表示します。

SCRIPTS_DIR="$(dirname "$0")"

WITH_AI=false
for arg in "$@"; do
    case $arg in
        --with-ai) WITH_AI=true ;;
    esac
done

FAILED=()

# 1つのインストールスクリプトを実行し、失敗したら記録して続行
run() {
    local label=$1
    local script=$2
    echo "[$label]"
    if ! bash "$SCRIPTS_DIR/$script"; then
        echo "❌ $label のインストールに失敗しました（続行します）"
        FAILED+=("$label ($script)")
    fi
    echo ""
}

echo "========================================="
echo "  全ツール一括インストール"
if [ "$WITH_AI" = true ]; then
    echo "  （AI Tools を含む）"
else
    echo "  （AI Tools は除外: --with-ai で追加）"
fi
echo "========================================="
echo ""

run "C/C++ 開発環境"                     install-c-cpp.sh
run "Rust"                               install-rust.sh
run "Node.js & npm"                      install-node.sh
run "Python 開発環境"                    install-python.sh

if [ "$WITH_AI" = true ]; then
    run "AI Tools: Claude Code"          install-claude-code.sh
fi

run "fzf（ファジーファインダー）"        install-fzf.sh
run "Atuin（シェル履歴管理）"            install-atuin.sh
run "Zoxide（スマートcd）"               install-zoxide.sh
run "機械学習ツール"                     install-ml-tools.sh
run "Starship（プロンプト）"             install-starship.sh
run "lazygit（Gitクライアント）"         install-lazygit.sh
run "GitHub CLI (gh)"                    install-gh.sh
run "Zellij（ターミナルマルチプレクサ）" install-zellij.sh
run "Yazi（ターミナルファイルマネージャ）" install-yazi.sh
run "marimo（リアクティブPythonノートブック）" install-marimo.sh
run "Typst（モダン組版システム）"        install-typst.sh
run "DuckDB（高速インプロセス分析DB）"   install-duckdb.sh

echo "========================================="
if [ ${#FAILED[@]} -eq 0 ]; then
    echo "✅ すべてのインストールが完了しました"
    echo "========================================="
else
    echo "⚠️  一部のインストールに失敗しました:"
    for item in "${FAILED[@]}"; do
        echo "  - $item"
    done
    echo ""
    echo "個別に再実行できます: bash $SCRIPTS_DIR/<スクリプト名>"
    echo "========================================="
    exit 1
fi
