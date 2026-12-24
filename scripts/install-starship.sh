#!/bin/bash
# Starship プロンプトセットアップスクリプト

set -e

# DOTFILES_DIR・IN_CONTAINER・INSTALL_DIR と install_bin などの共通関数
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

echo "=== Starship セットアップ ==="

# Starshipのインストール
if ! command -v starship &> /dev/null; then
    require_install_dir Starship
    echo "Starshipをインストール中..."
    # 公式の install.sh は、置き場所に書き込めないと自分で sudo を呼ぶ。sudo の扱いを install_bin に
    # 揃えるため、リリースの tar.gz を直接取ってくる。
    case "$(uname -m)" in
        aarch64 | arm64) STARSHIP_ARCH=aarch64 ;;
        *)               STARSHIP_ARCH=x86_64 ;;
    esac
    WORK_DIR=$(mktemp -d)
    curl -fLo "${WORK_DIR}/starship.tar.gz" \
        "https://github.com/starship/starship/releases/latest/download/starship-${STARSHIP_ARCH}-unknown-linux-musl.tar.gz"
    tar xf "${WORK_DIR}/starship.tar.gz" -C "${WORK_DIR}"
    install_bin "${WORK_DIR}/starship"
    rm -rf "${WORK_DIR}"
else
    echo "Starship は既にインストールされています"
fi

# 管理者が共有のバイナリだけを入れているときは、ここまで（設定のリンクは各ユーザーの install.sh が張る）
bin_only && exit 0

# 設定ファイルをシンボリックリンク
mkdir -p "$HOME/.config"
if [ -f "$DOTFILES_DIR/starship/starship.toml" ]; then
    ln -sf "$DOTFILES_DIR/starship/starship.toml" "$HOME/.config/starship.toml"
    echo "starship.toml をリンクしました"
fi

echo ""
echo "✅ Starship のセットアップ完了"
starship --version 2>/dev/null || echo "starship: バージョン確認失敗（シェルの再起動が必要かもしれません）"
echo ""
echo "💡 設定ファイル: ~/.config/starship.toml"
