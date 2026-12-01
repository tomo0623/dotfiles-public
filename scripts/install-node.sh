#!/bin/bash
# Node.js & npm セットアップスクリプト

set -e

echo "=== Node.js & npm セットアップ ==="

# nvmのインストール（Node.jsバージョン管理ツール）
if [ ! -d "$HOME/.nvm" ]; then
    echo "nvmをインストール中..."
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
    
    # nvmを即座に有効化
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
else
    echo "nvm は既にインストールされています"
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
fi

# Node.js LTS版をインストール
echo "Node.js LTSをインストール中..."
nvm install --lts
nvm use --lts
nvm alias default lts/*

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
if [ -f "$HOME/dotfiles/npmrc" ]; then
    ln -sf "$HOME/dotfiles/npmrc" "$HOME/.npmrc"
fi

echo ""
echo "✅ Node.js & npm のセットアップ完了"
node --version 2>/dev/null || echo "node: バージョン確認失敗"
npm --version 2>/dev/null || echo "npm: バージョン確認失敗"
