#!/bin/bash
# C/C++開発環境セットアップスクリプト

set -e

echo "=== C/C++ 開発環境セットアップ ==="

# システム更新
echo "パッケージリストを更新中..."
sudo apt update

# 基本的なビルドツール
echo "基本ビルドツールをインストール中..."
sudo apt install -y \
    build-essential \
    gcc-multilib \
    g++-multilib \
    gdb \
    make

# ビルドシステム
echo "ビルドシステムをインストール中..."
sudo apt install -y \
    cmake \
    ninja-build \
    meson \
    pkg-config \
    autoconf \
    automake \
    libtool

# Clang/LLVM
echo "Clang/LLVMをインストール中..."
sudo apt install -y \
    clang \
    lldb \
    lld \
    libclang-dev \
    clang-format \
    clang-tidy

# Protocol Buffers
echo "Protocol Buffersをインストール中..."
sudo apt install -y \
    protobuf-compiler \
    libprotobuf-dev

# デバッグ・解析ツール
echo "デバッグツールをインストール中..."
sudo apt install -y \
    valgrind \
    strace \
    ltrace \
    gdb \
    cgdb

# 一般的な開発ライブラリ
echo "開発ライブラリをインストール中..."
sudo apt install -y \
    libssl-dev \
    libffi-dev \
    libbz2-dev \
    libreadline-dev \
    libsqlite3-dev \
    libncurses5-dev \
    libncursesw5-dev \
    liblzma-dev \
    zlib1g-dev \
    libxml2-dev \
    libxmlsec1-dev

# 機械学習・数値計算ライブラリ
echo "数値計算ライブラリをインストール中..."
sudo apt install -y \
    libblas-dev \
    liblapack-dev \
    libopenblas-dev \
    libhdf5-dev \
    libatlas-base-dev

# ccacheのインストール（ビルド高速化）
echo "ビルド高速化ツールをインストール中..."
sudo apt install -y ccache

# ccache設定
if [ ! -f "$HOME/.ccache/ccache.conf" ]; then
    mkdir -p "$HOME/.ccache"
    cat > "$HOME/.ccache/ccache.conf" << 'EOF'
# ccache設定
max_size = 10.0G
compression = true
EOF
fi

echo ""
echo "✅ C/C++ 開発環境のセットアップ完了"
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
