#!/bin/bash
# C/C++開発環境セットアップスクリプト
#
# コンパイラやライブラリは apt で入れるので、管理者権限が要る（パッケージの一覧は setup-admin.sh の cpp グループ）。
#   管理者のアカウント: このスクリプトが setup-admin.sh を呼んで入れる
#   それ以外:           不足しているものと、管理者に頼むコマンドを表示して終わる（終了コード 20）
# ホームの下の設定（ccache）は、どちらの場合も行う。

set -e

# DOTFILES_DIR・IN_CONTAINER と ensure_system_groups などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== C/C++ 開発環境セットアップ ==="

# ccache設定（sudo 不要）
if [ ! -f "$HOME/.ccache/ccache.conf" ]; then
    mkdir -p "$HOME/.ccache"
    cat > "$HOME/.ccache/ccache.conf" << 'CONF'
# ccache設定
max_size = 10.0G
compression = true
CONF
fi

# システムパッケージ（apt）
pending=0
ensure_system_groups cpp || pending=1

echo ""
echo "=== インストール確認 ==="
command -v gcc &>/dev/null && echo "GCC: $(gcc --version | head -n1)" || echo "GCC: 未インストール"
command -v g++ &>/dev/null && echo "G++: $(g++ --version | head -n1)" || echo "G++: 未インストール"
command -v clang &>/dev/null && echo "Clang: $(clang --version | head -n1)" || echo "Clang: 未インストール"
command -v cmake &>/dev/null && echo "CMake: $(cmake --version | head -n1)" || echo "CMake: 未インストール"
command -v make &>/dev/null && echo "Make: $(make --version | head -n1)" || echo "Make: 未インストール"
command -v gdb &>/dev/null && echo "GDB: $(gdb --version | head -n1)" || echo "GDB: 未インストール"
command -v valgrind &>/dev/null && echo "Valgrind: $(valgrind --version)" || echo "Valgrind: 未インストール"
command -v protoc &>/dev/null && echo "Protoc: $(protoc --version)" || echo "Protoc: 未インストール"
echo ""

if [ $pending -eq 1 ]; then
    echo "⏸  C/C++ 開発環境: 管理者に apt パッケージを入れてもらう必要があります（cpp グループ）"
    exit "$EXIT_PENDING"
fi
echo "✅ C/C++ 開発環境のセットアップ完了"
