#!/bin/bash
# Node.js & npm セットアップスクリプト（すべて ~/.nvm に入る。sudo 不要）

set -e

# DOTFILES_DIR と github_latest_tag などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== Node.js & npm セットアップ ==="

# nvmのインストール（Node.jsバージョン管理ツール）
export NVM_DIR="$HOME/.nvm"
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
    NVM_VERSION=$(github_latest_tag nvm-sh/nvm || true)
    if [ -z "$NVM_VERSION" ]; then
        echo "⚠️  バージョン取得失敗。デフォルトバージョンを使用します..."
        NVM_VERSION="v0.42.0"
    fi
    echo "nvm ${NVM_VERSION} をインストール中..."
    # PROFILE=/dev/null: ~/.zshrc を書き換えさせない（nvm の読み込みは zsh/host.zsh に書いてある）
    curl -fsSL -o- "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh" | PROFILE=/dev/null bash
else
    echo "nvm は既にインストールされています"
fi

# nvmを即座に有効化（nvm.sh は未定義の変数や失敗する内部コマンドを使うので、set -e を外して読む）
set +e
\. "$NVM_DIR/nvm.sh"
set -e

# Node.js LTS版をインストール
echo "Node.js LTSをインストール中..."
nvm install --lts
nvm use --lts
nvm alias default 'lts/*'

# 最近の Node.js は libatomic.so.1 を使う。無い環境では node が起動できない
if ! node --version &> /dev/null; then
    if ! ldconfig -p 2>/dev/null | grep -q 'libatomic\.so\.1'; then
        echo "⏸  Node.js: libatomic.so.1 が無いので node を起動できません。管理者に base グループ（libatomic1）を入れてもらってから、もう一度実行してください"
        exit "$EXIT_PENDING"
    fi
    echo "❌ node を起動できません"
    node --version
    exit 1
fi

# グローバルパッケージのインストール
echo "グローバルnpmパッケージをインストール中..."
npm install -g \
    yarn \
    pnpm \
    typescript \
    ts-node \
    prettier \
    eslint \
    nodemon \
    http-server

# .npmrc設定ファイルをシンボリックリンク
link_config "npmrc" "$HOME/.npmrc"

echo ""
echo "✅ Node.js & npm のセットアップ完了"
node --version 2>/dev/null || echo "node: バージョン確認失敗"
npm --version 2>/dev/null || echo "npm: バージョン確認失敗"
