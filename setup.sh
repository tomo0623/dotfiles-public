#!/bin/bash
# =============================================================================
# setup.sh - 新しいPCのセットアップ（ワンコマンドブートストラップ）
#
# 使い方（curl | bash では read が動かないため以下を推奨）:
#   bash <(curl -fsSL https://raw.githubusercontent.com/tomo0623/dotfiles-public/main/setup.sh)
#
# または手動:
#   curl -fsSL https://raw.githubusercontent.com/tomo0623/dotfiles-public/main/setup.sh -o /tmp/setup.sh
#   bash /tmp/setup.sh
#
# クローン元は環境変数 DOTFILES_REPO で上書きできます:
#   DOTFILES_REPO=https://github.com/tomo0623/dotfiles-public.git bash setup.sh
# =============================================================================

set -e

# --- クローン元リポジトリ（公開時に自分のURLへ書き換える） ---
DOTFILES_REPO="${DOTFILES_REPO:-https://github.com/tomo0623/dotfiles-public.git}"

# --- カラー定義 ---
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

info()    { echo -e "${GREEN}[INFO]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
section() { echo -e "\n${CYAN}============================================${NC}"; \
            echo -e "${CYAN} $1${NC}"; \
            echo -e "${CYAN}============================================${NC}"; }

# =============================================================================
# 0. root チェック
# =============================================================================
if [ "$EUID" -eq 0 ]; then
    echo -e "${RED}[ERROR]${NC} rootでは実行しないでください。通常ユーザーで実行してください。"
    exit 1
fi

echo -e "${GREEN}"
echo "  ██████╗  ██████╗ ████████╗███████╗██╗██╗     ███████╗███████╗"
echo "  ██╔══██╗██╔═══██╗╚══██╔══╝██╔════╝██║██║     ██╔════╝██╔════╝"
echo "  ██║  ██║██║   ██║   ██║   █████╗  ██║██║     █████╗  ███████╗"
echo "  ██║  ██║██║   ██║   ██║   ██╔══╝  ██║██║     ██╔══╝  ╚════██║"
echo "  ██████╔╝╚██████╔╝   ██║   ██║     ██║███████╗███████╗███████║"
echo "  ╚═════╝  ╚═════╝    ╚═╝   ╚═╝     ╚═╝╚══════╝╚══════╝╚══════╝"
echo -e "${NC}"
echo "  セットアップを開始します"
echo ""

# =============================================================================
# 1. 基本ツールのインストール
# =============================================================================
section "1. 基本ツールのインストール"

info "パッケージリストを更新中..."
sudo apt-get update -qq

info "必須パッケージをインストール中..."
sudo apt-get install -y \
    git \
    curl \
    wget \
    zsh

info "基本ツールのインストール完了"

# =============================================================================
# 2. dotfiles のクローン（HTTPS）
# =============================================================================
section "2. dotfiles のクローン"

DOTFILES_DIR="$HOME/dotfiles"

if [ -d "$DOTFILES_DIR" ]; then
    warn "~/dotfiles は既に存在します。git pull で更新します。"
    git -C "$DOTFILES_DIR" pull
else
    info "dotfiles をクローン中... ($DOTFILES_REPO)"
    git clone "$DOTFILES_REPO" "$DOTFILES_DIR"
    info "クローン完了: $DOTFILES_DIR"
fi

# =============================================================================
# 3. install.sh に委譲（Oh My Zsh / シンボリックリンク / ツール選択 / シェル変更）
# =============================================================================
section "3. dotfiles セットアップ（install.sh）"

info "install.sh を起動します..."
bash "$DOTFILES_DIR/install.sh"
