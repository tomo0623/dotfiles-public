#!/bin/bash
# GitHub CLI (gh) セットアップスクリプト

set -e

echo "=== GitHub CLI (gh) セットアップ ==="

# ghのインストール
if ! command -v gh &> /dev/null; then
    echo "GitHub CLI をインストール中..."

    # 公式aptリポジトリを追加
    sudo mkdir -p -m 755 /etc/apt/keyrings
    wget -qO- https://cli.github.com/packages/githubcli-archive-keyring.gpg \
        | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null
    sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
        | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
    sudo apt-get update
    sudo apt-get install gh -y
else
    echo "GitHub CLI は既にインストールされています"
    echo "最新版に更新中..."
    sudo apt-get update && sudo apt-get install --only-upgrade gh -y 2>/dev/null || true
fi

echo ""
echo "✅ GitHub CLI のセットアップ完了"
gh --version 2>/dev/null || echo "gh: バージョン確認失敗"
echo ""
echo "💡 使い方:"
echo "  - gh auth login: GitHubにログイン"
echo "  - gh pr create: プルリクエスト作成"
echo "  - gh issue list: イシュー一覧"
echo "  - gh repo clone <repo>: リポジトリをクローン"
