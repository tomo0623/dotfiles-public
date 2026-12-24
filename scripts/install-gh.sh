#!/bin/bash
# GitHub CLI (gh) セットアップスクリプト
#
# gh は apt で入れる（setup-admin.sh の cli グループ。GitHub 公式の apt リポジトリを登録するので、
# apt upgrade で更新される）。全ユーザーで共有するもので、入れるには管理者権限が要る。
#   管理者のアカウント: このスクリプトが setup-admin.sh を呼んで入れる
#   それ以外:           管理者に頼むコマンドを表示して終わる（終了コード 20）

set -e

# DOTFILES_DIR・IN_CONTAINER と ensure_system_groups などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== GitHub CLI (gh) セットアップ ==="

if command -v gh &> /dev/null; then
    echo "GitHub CLI は既にインストールされています"
else
    ensure_system_groups cli || true
    if ! command -v gh &> /dev/null; then
        echo "⏸  GitHub CLI: 管理者に cli グループ（gh）を入れてもらってから、もう一度実行してください"
        exit "$EXIT_PENDING"
    fi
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
