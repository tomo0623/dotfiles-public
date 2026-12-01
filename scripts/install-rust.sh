#!/bin/bash
# Rust セットアップスクリプト

set -e

echo "=== Rust セットアップ ==="

# Rustupのインストール
if ! command -v rustup &> /dev/null; then
    echo "Rustupをインストール中..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    
    # Cargoのパスを即座に有効化
    source "$HOME/.cargo/env"
else
    echo "Rust は既にインストールされています"
    source "$HOME/.cargo/env"
fi

# 最新の安定版に更新
echo "Rustを最新版に更新中..."
rustup update stable
rustup default stable

# 便利なコンポーネントを追加
echo "追加コンポーネントをインストール中..."
rustup component add \
    rustfmt \
    clippy \
    rust-analyzer

# 便利なツールをインストール
echo "Cargoツールをインストール中..."
cargo install \
    cargo-edit \
    cargo-watch \
    ripgrep \
    fd-find \
    bat \
    eza \
    tokei

# Cargo設定ファイルをシンボリックリンク
mkdir -p "$HOME/.cargo"
if [ -f "$HOME/dotfiles/cargo/config.toml" ]; then
    ln -sf "$HOME/dotfiles/cargo/config.toml" "$HOME/.cargo/config.toml"
fi

echo ""
echo "✅ Rust のセットアップ完了"
rustc --version 2>/dev/null || echo "rustc: バージョン確認失敗"
cargo --version 2>/dev/null || echo "cargo: バージョン確認失敗"
