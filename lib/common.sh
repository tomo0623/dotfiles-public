# shellcheck shell=bash
# =============================================================================
# lib/common.sh - install.sh と scripts/*.sh が共通で使う変数と関数
#
# 使い方（各スクリプトの先頭で）:
#   source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"
#
# 提供するもの:
#   DOTFILES_DIR   この dotfiles リポジトリの場所（クローン先がどこでも動く）
#   DOTFILES_ENV   "host" か "container"（lib/detect-env.sh が判定）
#   IN_CONTAINER   コンテナなら 1、ホストなら空
#   INSTALL_DIR    バイナリの置き場所（ホスト: /usr/local/bin、コンテナ: ~/.local/bin）
#   install_bin    バイナリを INSTALL_DIR に置く（書き込めるなら sudo を使わない）
#   apt_install    apt でパッケージを入れる（コンテナでは何もしない）
#   extract_zip    zip を展開する（unzip が無ければ python3 を使う）
#   link_config    設定ファイルのシンボリックリンクを張る
# =============================================================================

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export DOTFILES_DIR

# shellcheck source=lib/detect-env.sh
. "$DOTFILES_DIR/lib/detect-env.sh"

if [ "$DOTFILES_ENV" = container ]; then
    IN_CONTAINER=1
else
    IN_CONTAINER=""
fi
export IN_CONTAINER

# コンテナでは sudo が使えない（またはパスワードを求められる）ことがあるので、
# 自分のホームの下に置く。ホストは従来どおり /usr/local/bin。
if [ -z "${INSTALL_DIR:-}" ]; then
    if [ -n "$IN_CONTAINER" ]; then
        INSTALL_DIR="$HOME/.local/bin"
    else
        INSTALL_DIR="/usr/local/bin"
    fi
fi
export INSTALL_DIR

# ~/.local/bin に入れたツールを、同じ実行の中で「インストール済み」と判定できるようにする
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac

# install_bin <ファイル>...
#   バイナリを INSTALL_DIR に実行権限付きで置く。
#   INSTALL_DIR に書き込めれば sudo を使わない。書き込めないときは、ホストでだけ sudo を使う。
install_bin() {
    mkdir -p "$INSTALL_DIR" 2>/dev/null || true
    if [ -w "$INSTALL_DIR" ]; then
        install -m 755 "$@" "$INSTALL_DIR"
    elif [ -z "$IN_CONTAINER" ] && command -v sudo >/dev/null 2>&1; then
        sudo install -m 755 "$@" "$INSTALL_DIR"
    else
        echo "❌ $INSTALL_DIR に書き込めません（INSTALL_DIR で置き場所を指定できます）" >&2
        return 1
    fi
}

# apt_install <パッケージ>...
#   ホスト: sudo apt-get install -y で入れる。
#   コンテナ: 何もしないで 1 を返す。apt で入れるものはチームの Dockerfile に書く
#   （コンテナを作るたびに apt が走ると遅く、メンバーごとに中身がずれるため）。
apt_install() {
    if [ -n "$IN_CONTAINER" ]; then
        echo "  ℹ️  コンテナなので apt はスキップ: $*（必要ならイメージ側に入れる）"
        return 1
    fi
    sudo apt-get install -y "$@"
}

# extract_zip <zip> <展開先>
extract_zip() {
    if command -v unzip >/dev/null 2>&1; then
        unzip -q "$1" -d "$2"
    elif command -v python3 >/dev/null 2>&1; then
        python3 -m zipfile -e "$1" "$2"
    else
        echo "❌ unzip も python3 もありません" >&2
        return 1
    fi
}

# link_config <dotfiles 内のパス> <リンクを置く場所>
#   リンク元が無ければ何もしない。
link_config() {
    local src="$DOTFILES_DIR/$1" dst="$2"
    [ -e "$src" ] || return 0
    mkdir -p "$(dirname "$dst")"
    ln -sfn "$src" "$dst"
    echo "リンク: $dst -> $src"
}
