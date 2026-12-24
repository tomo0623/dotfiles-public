#!/bin/bash
# Python開発環境セットアップスクリプト
#
# uv・pyenv・poetry と各ツールは、すべてホームの下に入る（sudo 不要）。
# apt で入れるもの（python3-dev や、pyenv で Python をビルドするためのライブラリ）は
# setup-admin.sh の python グループ。無くても uv は使えるので、不足は知らせるだけで先へ進む。

set -e

# DOTFILES_DIR と ensure_uv・ensure_system_groups などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== Python開発環境セットアップ ==="

# システムパッケージ（apt）。管理者なら入れる。そうでなければ依頼文を表示して続ける
ensure_system_groups python \
    || echo "ℹ️  python グループの apt パッケージが不足しています（uv で作る環境には影響しません。続けます）"

# uvのインストール（高速パッケージマネージャ・仮想環境管理）
if command -v uv &> /dev/null; then
    echo "uv は既にインストールされています"
fi
ensure_uv

# pyenvのインストール（複数Pythonバージョン管理）
# ※ pyenv で Python をビルドするには python グループの apt パッケージが要る。
#    無い環境では、ビルド済みの Python を入れる uv python install 3.12 が使える。
if [ ! -d "$HOME/.pyenv" ]; then
    echo "pyenvをインストール中..."
    curl -fsSL https://pyenv.run | bash
else
    echo "pyenv は既にインストールされています"
fi

# よく使うツールのインストール（uv toolでグローバルインストール）
echo "Python開発ツールをインストール中..."
failed=()
for tool in poetry ipython jupyterlab black ruff mypy pytest httpie; do
    uv tool install "$tool" || failed+=("$tool")
done

echo ""
echo "📌 プロジェクトの開始方法："
echo "   1. プロジェクトディレクトリ作成: mkdir my-project && cd my-project"
echo "   2. 仮想環境作成:               uv venv"
echo "   3. 仮想環境有効化:             source .venv/bin/activate"
echo "   4. パッケージインストール:      uv pip install numpy pandas torch ..."
echo "   5. グローバルツール実行:        uv tool install <tool> / uvx <tool>"
echo ""
python3 --version 2>/dev/null || echo "python3: 未インストール（uv python install 3.12 で入れられます）"
uv --version 2>/dev/null || echo "uv: バージョン確認失敗"
if [ ${#failed[@]} -gt 0 ]; then
    echo "❌ インストールに失敗したツール: ${failed[*]}"
    exit 1
fi
echo "✅ Python開発環境のセットアップ完了"
