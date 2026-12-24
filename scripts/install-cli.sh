#!/bin/bash
# コマンドラインの基本ツール（ripgrep・fd・bat・eza・tokei）セットアップスクリプト
#
# どれも apt で入れる（setup-admin.sh の cli グループ）。全ユーザーで共有するもので、
# 入れるには管理者権限が要る。無くても困らない（.aliases は、入っているときだけ ls / cat / grep を
# 置き換える）ので、不足していても「管理者の対応待ち」にはせず、知らせるだけで終わる。
#
# Ubuntu の apt では、fd は fdfind、bat は batcat という名前で入る。.aliases が fd / bat に読み替える。

set -e

# DOTFILES_DIR・IN_CONTAINER と ensure_system_groups などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== コマンドラインツール（rg・fd・bat・eza）セットアップ ==="

ensure_system_groups cli \
    || echo "ℹ️  cli グループの一部が不足しています（管理者に入れてもらうと、ls / cat / grep が置き換わります）"

echo ""
for pair in "rg:rg" "fd:fd fdfind" "bat:bat batcat" "eza:eza" "tokei:tokei"; do
    name="${pair%%:*}"
    found=""
    for c in ${pair#*:}; do
        command -v "$c" &> /dev/null && { found="$c"; break; }
    done
    if [ -n "$found" ]; then
        echo "  ✅ $name（$(command -v "$found")）"
    else
        echo "  －  $name: 未インストール"
    fi
done
echo ""
echo "✅ コマンドラインツールの確認完了"
