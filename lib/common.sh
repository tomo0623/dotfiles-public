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
#   EXIT_PENDING   「管理者にパッケージを入れてもらうまで進められない」を表す終了コード（20）
#   install_bin    バイナリを INSTALL_DIR に置く（書き込めるなら sudo を使わない）
#   require_install_dir   INSTALL_DIR に置けないアカウントなら「管理者の対応待ち」で終わる
#   bin_only       管理者が共有のバイナリだけを入れているところか（setup-admin.sh から呼ばれた）
#   can_sudo       このアカウントで sudo を使ってよいか（管理者か）
#   ensure_system_groups  共有するもの（apt パッケージなど）のグループが揃っているか調べ、管理者なら入れる
#   github_latest_tag     GitHub の最新リリースのタグ名を調べる
#   ensure_uv      uv が無ければ入れる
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

# バイナリの置き場所。
#   ホスト:   /usr/local/bin（全ユーザーで共有する。書き込むのは管理者だけ）
#   コンテナ: ~/.local/bin（sudo が使えないことがあるので、自分のホームの下に置く）
# 管理者に頼めない事情があって自分のホームに入れたいときは、INSTALL_DIR=~/.local/bin を付けて実行する。
if [ -z "${INSTALL_DIR:-}" ]; then
    if [ -n "$IN_CONTAINER" ]; then
        INSTALL_DIR="$HOME/.local/bin"
    else
        INSTALL_DIR="/usr/local/bin"
    fi
fi
export INSTALL_DIR

# 「管理者にシステムパッケージを入れてもらうまで進められない」ときの終了コード。
# install.sh は、これを「失敗」ではなく「管理者の対応待ち」として数える。
EXIT_PENDING=20

# ~/.local/bin に入れたツールを、同じ実行の中で「インストール済み」と判定できるようにする
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac

# install_bin <ファイル>...
#   バイナリを INSTALL_DIR に実行権限付きで置く。
#   INSTALL_DIR に書き込めれば sudo を使わない。書き込めないときは、管理者のときだけ sudo を使う。
install_bin() {
    mkdir -p "$INSTALL_DIR" 2>/dev/null || true
    if [ -w "$INSTALL_DIR" ]; then
        install -m 755 "$@" "$INSTALL_DIR"
    elif can_sudo; then
        sudo install -m 755 "$@" "$INSTALL_DIR"
    else
        echo "❌ $INSTALL_DIR に書き込めません（INSTALL_DIR で置き場所を指定できます）" >&2
        return 1
    fi
}

# require_install_dir <ツールの表示名>
#   INSTALL_DIR に書き込めず、sudo も使えないアカウントでは、ダウンロードを始める前に
#   「管理者の対応待ち」（EXIT_PENDING）で終わる。共有のツールを入れるスクリプトが、
#   「まだ入っていない」と分かった直後に呼ぶ。
require_install_dir() {
    mkdir -p "$INSTALL_DIR" 2>/dev/null || true
    [ -w "$INSTALL_DIR" ] && return 0
    can_sudo && return 0
    echo "⏸  $1: $INSTALL_DIR（全ユーザーで共有する場所）に入れるには、管理者権限が要ります。"
    echo "    管理者に tools グループを入れてもらってください（bash setup-admin.sh --check で依頼文を表示できます）。"
    echo "    自分のホームに入れる場合は、INSTALL_DIR=~/.local/bin を付けて、もう一度実行します。"
    exit "$EXIT_PENDING"
}

# bin_only
#   setup-admin.sh が共有のバイナリを入れるために呼んだときは真。
#   このときスクリプトは、バイナリを置いたら終わる（設定のリンクや使い方の表示をしない）。
bin_only() {
    [ -n "${DOTFILES_BIN_ONLY:-}" ]
}

# can_sudo
#   このアカウントで sudo を使ってよいか。DOTFILES_SUDO=0 / 1 で上書きできる
#   （install.sh の --no-sudo / --sudo）。
#   sudo -n true で試すと、権限の無いアカウントでは「sudoers に無い」という記録が
#   管理者に残る。そこで、試さずに所属グループ（sudo・admin・wheel）だけで判定する。
can_sudo() {
    case "${DOTFILES_SUDO:-auto}" in
        0 | no | false) return 1 ;;
        1 | yes | true) return 0 ;;
    esac
    [ -n "$IN_CONTAINER" ] && return 1
    [ "$(id -u)" -eq 0 ] && return 0
    command -v sudo >/dev/null 2>&1 || return 1
    id -nG | tr ' ' '\n' | grep -qxE 'sudo|admin|wheel'
}

# missing_system_packages <グループ>...
#   まだ入っていない apt パッケージを 1 行で表示する（グループは setup-admin.sh を参照）。
missing_system_packages() {
    bash "$DOTFILES_DIR/setup-admin.sh" --list-missing --groups "$*"
}

# ensure_system_groups <グループ>...
#   apt パッケージのグループが揃っているかを調べる。戻り値は 0 = 揃っている、1 = 不足が残っている。
#   不足があるとき: 管理者なら setup-admin.sh で入れる。管理者でなければ、管理者への依頼文を表示する。
#   install.sh から呼ばれたとき（DOTFILES_SYSTEM_DONE=1）は、install.sh がまとめて処理と表示を
#   するので、ここでは調べるだけ。コンテナでは何もしない（必要なものはチームのイメージ側に入れる）。
ensure_system_groups() {
    [ -n "$IN_CONTAINER" ] && return 0
    [ -z "$(missing_system_packages "$@")" ] && return 0
    [ -n "${DOTFILES_SYSTEM_DONE:-}" ] && return 1
    if can_sudo; then
        bash "$DOTFILES_DIR/setup-admin.sh" --groups "$*" || true
        [ -z "$(missing_system_packages "$@")" ] && return 0
    fi
    bash "$DOTFILES_DIR/setup-admin.sh" --check --groups "$*" || true
    return 1
}

# github_latest_tag <owner/repo>
#   最新リリースのタグ名（例: v1.2.3）を表示する。
#   API（1 時間に 60 回まで）ではなく、releases/latest の転送先の URL から読み取る。
github_latest_tag() {
    local url
    url=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$1/releases/latest") || return 1
    case "$url" in
        */tag/*) echo "${url##*/tag/}" ;;
        *) return 1 ;;
    esac
}

# ensure_uv
#   uv が無ければ ~/.local/bin に入れる。シェルの設定ファイルは書き換えさせない
#   （~/.local/bin は zsh/common.zsh が PATH に通す）。
ensure_uv() {
    command -v uv >/dev/null 2>&1 && return 0
    echo "uvをインストール中..."
    curl -LsSf https://astral.sh/uv/install.sh | env UV_NO_MODIFY_PATH=1 INSTALLER_NO_MODIFY_PATH=1 sh
    command -v uv >/dev/null 2>&1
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
