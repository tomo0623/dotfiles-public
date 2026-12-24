#!/bin/bash
# Rust セットアップスクリプト
#
# Rust で開発する人だけが入れる（install.sh の「すべて」では、入れるかどうかを確認する）。
# rg・fd・bat・eza は、ここではなく apt で入れる（scripts/install-cli.sh）。
# Rust 本体（rustup）も cargo のツールも ~/.cargo に入るので、sudo は使わない。
# ただし cargo のビルドには C コンパイラ（cc）が要る。無いときは、管理者なら入れ、
# そうでなければ管理者に頼むコマンドを表示して終わる（終了コード 20）。

set -e

# DOTFILES_DIR・IN_CONTAINER と ensure_system_groups などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== Rust セットアップ ==="

# C コンパイラの確認（リンカとして使う）
if ! command -v cc &> /dev/null; then
    ensure_system_groups cpp || true
    if ! command -v cc &> /dev/null; then
        echo "⏸  Rust: C コンパイラ（gcc）がありません。管理者に cpp グループを入れてもらってから、もう一度実行してください"
        exit "$EXIT_PENDING"
    fi
fi

# Rustupのインストール
if ! command -v rustup &> /dev/null && [ ! -x "$HOME/.cargo/bin/rustup" ]; then
    echo "Rustupをインストール中..."
    # --no-modify-path: ~/.zshrc などを書き換えさせない（~/.cargo/env の読み込みは zsh/host.zsh に書いてある）
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
else
    echo "Rust は既にインストールされています"
fi
# Cargoのパスを即座に有効化
[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"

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

# Cargo設定ファイルをシンボリックリンク（ビルドより先に張る。ジョブ数などの設定がビルドにも効く）
link_config "cargo/config.toml" "$HOME/.cargo/config.toml"

# 便利なツールをインストール
# 1 個ずつ入れる: どれかのビルドが失敗しても、残りは入るようにする
echo "Cargoツールをインストール中...（ソースからビルドするので数分かかります）"
failed=()
crates="cargo-edit cargo-watch"
# tokei（行数を数える）は、apt に無い OS（Ubuntu 24.04 まで）でだけ cargo で入れる
command -v tokei &> /dev/null || crates="$crates tokei"
for crate in $crates; do
    cargo install --locked "$crate" || failed+=("$crate")
done

echo ""
rustc --version 2>/dev/null || echo "rustc: バージョン確認失敗"
cargo --version 2>/dev/null || echo "cargo: バージョン確認失敗"
if [ ${#failed[@]} -gt 0 ]; then
    echo "❌ ビルドに失敗した cargo ツール: ${failed[*]}"
    echo "   個別に入れ直せます（例）: cargo install --locked ${failed[0]}"
    exit 1
fi
echo "✅ Rust のセットアップ完了"
