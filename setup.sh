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
#
# 管理者権限（sudo）が無いアカウントでも、同じコマンドで実行できます。
#   - sudo が要るのは apt パッケージだけ。それは setup-admin.sh（管理者が 1 台につき 1 回実行）にまとめてある
#   - 管理者のアカウントで実行すると、不足している apt パッケージも続けて入れる
#   - 一般のアカウントで実行すると、ホームの下に入れられるものを入れ、
#     不足している apt パッケージと「管理者に頼むコマンド」を最後に表示する
#
# 引数は、そのまま install.sh に渡します（例: bash setup.sh --select 7 / bash setup.sh --no-sudo）。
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
# 1. クローンに必要なコマンドの確認（git と curl）
# =============================================================================
section "1. 必要なコマンドの確認"

RAW_URL="https://raw.githubusercontent.com/tomo0623/dotfiles-public/main"

# このアカウントで sudo を使ってよいか（lib/common.sh の can_sudo と同じ判定。
# 権限の無いアカウントで sudo を試すと管理者に記録が残るので、所属グループだけで判定する）
can_sudo() {
    for arg in "$@"; do [ "$arg" = "--no-sudo" ] && return 1; done
    for arg in "$@"; do [ "$arg" = "--sudo" ] && return 0; done
    [ "${DOTFILES_SUDO:-}" = 0 ] && return 1
    [ "${DOTFILES_SUDO:-}" = 1 ] && return 0
    command -v sudo > /dev/null 2>&1 || return 1
    id -nG | tr ' ' '\n' | grep -qxE 'sudo|admin|wheel'
}

MISSING=""
for cmd in git curl; do
    command -v "$cmd" > /dev/null 2>&1 || MISSING="$MISSING $cmd"
done

if [ -z "$MISSING" ]; then
    info "git と curl があります"
elif can_sudo "$@"; then
    info "必須パッケージをインストール中...（sudo のパスワードを聞かれます）"
    sudo apt-get update -qq
    sudo apt-get install -y git curl ca-certificates
else
    echo -e "${RED}[ERROR]${NC} 次のコマンドがありません:$MISSING"
    echo ""
    echo "このアカウントは sudo を使えないので、管理者（sudo が使えるアカウント）に"
    echo "次のどちらかを実行してもらってから、もう一度このスクリプトを実行してください。"
    echo ""
    echo "  A) この dotfiles が使う apt パッケージを、まとめて入れる（おすすめ）"
    echo "     bash <(curl -fsSL $RAW_URL/setup-admin.sh)"
    echo ""
    echo "  B) 最低限のもの（zsh・git・curl など）だけを入れる"
    echo "     bash <(curl -fsSL $RAW_URL/setup-admin.sh) --groups base"
    echo ""
    echo "  curl も無い PC では、先に sudo apt-get install -y curl を実行します。"
    exit 1
fi

# =============================================================================
# 2. dotfiles のクローン（HTTPS）
# =============================================================================
section "2. dotfiles のクローン"

DOTFILES_DIR="$HOME/dotfiles"

if [ -d "$DOTFILES_DIR/.git" ]; then
    warn "~/dotfiles は既に存在します。git pull で更新します。"
    git -C "$DOTFILES_DIR" pull --ff-only \
        || warn "git pull に失敗しました（手元に変更があるのかもしれません）。いまの内容のまま続けます。"
elif [ -e "$DOTFILES_DIR" ]; then
    echo -e "${RED}[ERROR]${NC} $DOTFILES_DIR は既にありますが、Git リポジトリではありません。別の名前に変えてから、もう一度実行してください。"
    exit 1
else
    info "dotfiles をクローン中... ($DOTFILES_REPO)"
    git clone "$DOTFILES_REPO" "$DOTFILES_DIR"
    info "クローン完了: $DOTFILES_DIR"
fi

# =============================================================================
# 3. install.sh に委譲（apt パッケージ / Oh My Zsh / シンボリックリンク / ツール選択 / シェル変更）
# =============================================================================
section "3. dotfiles セットアップ（install.sh）"

info "install.sh を起動します..."
bash "$DOTFILES_DIR/install.sh" "$@"
