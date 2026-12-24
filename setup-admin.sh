#!/bin/bash
# =============================================================================
# setup-admin.sh - 管理者（sudo が使えるアカウント）が、PC 1 台につき 1 回だけ実行する
#
# この dotfiles が使う「全ユーザーで共有するもの」を入れる。
#   - apt パッケージ（zsh、gcc、ripgrep、gh など）
#   - /usr/local/bin に置くツール（Starship・lazygit・Zellij・Yazi・DuckDB・Typst）
# 個人の設定や、アカウントごとに持つ道具（uv・Node.js・Rust など）は、各ユーザーが
# 自分のアカウントで setup.sh / install.sh を実行して入れる（sudo は不要）。
#
# 使い方（このファイル単体で動く。dotfiles のクローンは不要）:
#   bash <(curl -fsSL https://raw.githubusercontent.com/tomo0623/dotfiles-public/main/setup-admin.sh)
#
#   bash setup-admin.sh                      不足しているものをすべて入れる
#   bash setup-admin.sh --groups "base cpp"  グループを選んで入れる
#   bash setup-admin.sh --chsh alice         ユーザー alice のログインシェルを zsh に変える（続けて書ける）
#   bash setup-admin.sh --check              調べるだけ（sudo 不要）。不足があれば、管理者への依頼文を表示する
#   bash setup-admin.sh --list-missing       不足しているものの名前だけを 1 行で表示（スクリプトから使う）
#
# グループ:
#   base    zsh・git・curl と、ツールの展開・実行に要る小さなもの（必須）
#   cli     ripgrep・fd・bat・eza・tokei・gh（apt）
#   tools   Starship・lazygit・Zellij・Yazi・DuckDB・Typst（/usr/local/bin に置く。apt ではない）
#   cpp     C/C++ 開発環境（Rust のビルドにも必要）
#   python  python3-dev と、pyenv で Python をビルドするためのライブラリ
#   ml      htop・nvtop・tmux・screen
#   extras  Yazi のプレビューを助けるツール
# =============================================================================

set -u

REPO_RAW="${DOTFILES_RAW_URL:-https://raw.githubusercontent.com/tomo0623/dotfiles-public/main}"
REPO_TARBALL="${DOTFILES_TARBALL_URL:-https://github.com/tomo0623/dotfiles-public/archive/refs/heads/main.tar.gz}"
ALL_GROUPS="base cli tools cpp python ml extras"

# tools グループ: apt ではなく、scripts/install-<名前>.sh が /usr/local/bin に置くツール
SHARED_TOOLS="starship lazygit zellij yazi duckdb typst"
SHARED_BIN_DIR="${DOTFILES_SHARED_BIN_DIR:-/usr/local/bin}"

# --- グループごとのパッケージ一覧（apt のパッケージ名を書く場所は、ここだけ） ---
group_packages() {
    case "$1" in
        base)
            # xz-utils は Typst の展開に、libatomic1 は Node.js の実行に要る
            echo "zsh git curl wget ca-certificates unzip xz-utils file libatomic1"
            ;;
        cli)
            # この OS の apt に無いもの（22.04 の eza、24.04 までの tokei）は、自動で飛ばす
            echo "ripgrep fd-find bat eza tokei gh"
            ;;
        tools)
            echo "" # apt ではない（SHARED_TOOLS を見る）
            ;;
        cpp)
            # gcc-multilib は amd64 にしか無い
            local multilib=""
            [ "$(dpkg --print-architecture 2>/dev/null)" = amd64 ] && multilib="gcc-multilib g++-multilib"
            echo "build-essential $multilib gdb make ccache" \
                "cmake ninja-build meson pkg-config autoconf automake libtool" \
                "clang lldb lld libclang-dev clang-format clang-tidy" \
                "protobuf-compiler libprotobuf-dev" \
                "valgrind strace ltrace cgdb" \
                "libssl-dev libffi-dev libbz2-dev libreadline-dev libsqlite3-dev libncurses-dev" \
                "liblzma-dev zlib1g-dev libxml2-dev libxmlsec1-dev" \
                "libblas-dev liblapack-dev libopenblas-dev libhdf5-dev"
            ;;
        python)
            echo "python3-pip python3-venv python3-dev python3-full" \
                "build-essential make llvm xz-utils tk-dev" \
                "libssl-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev libncurses-dev" \
                "libxml2-dev libxmlsec1-dev libffi-dev liblzma-dev"
            ;;
        ml)
            echo "htop nvtop tmux screen"
            ;;
        extras)
            echo "ffmpegthumbnailer unar jq poppler-utils imagemagick"
            ;;
        *)
            echo "不明なグループ: $1（使えるのは: $ALL_GROUPS）" >&2
            return 1
            ;;
    esac
}

# 不足していると何に困るか（--check の表示に使う）
group_impact() {
    case "$1" in
        base)   echo "zsh・git・curl は必須です。それ以外は一部のツール（Yazi・Typst・Node.js）が使います" ;;
        cli)    echo "rg・fd・bat・eza（ls / cat / grep の置き換え）と GitHub CLI が使えません" ;;
        tools)  echo "Starship（プロンプト）・lazygit・Zellij・Yazi・DuckDB・Typst が使えません" ;;
        cpp)    echo "C/C++ 開発環境と Rust（cargo のビルドに gcc が要る）が使えません" ;;
        python) echo "pyenv での Python のビルドと、C 拡張のビルドができません（uv だけを使うなら無くても動きます）" ;;
        ml)     echo "htop・nvtop・tmux・screen が使えません" ;;
        extras) echo "Yazi の動画・PDF・アーカイブのプレビューが出ません（無くても動きます）" ;;
    esac
}

is_installed() {
    [ "$(dpkg-query -W -f='${db:Status-Status}' "$1" 2>/dev/null)" = installed ]
}

# apt のパッケージ一覧（apt-get update の結果）が手元にあるか
apt_lists_present() {
    ls /var/lib/apt/lists/*_Packages* >/dev/null 2>&1
}

# 引数のうち、この OS の apt に存在しないパッケージ名を表示する。
# パッケージ一覧が手元に無いときは判定できないので、何も表示しない。
unavailable_packages() {
    [ $# -gt 0 ] || return 0
    apt_lists_present || return 0
    LC_ALL=C apt-cache policy "$@" 2>/dev/null | awk -v want="$*" '
        /^[^ ].*:$/  { pkg = $1; sub(/:$/, "", pkg) }
        /Candidate:/ { if ($2 != "(none)") ok[pkg] = 1 }
        END          { n = split(want, w, " "); for (i = 1; i <= n; i++) if (!(w[i] in ok)) print w[i] }
    '
}

# apt 以外の方法（cargo など）で同じコマンドがすでに入っていれば、そのパッケージは足りているとみなす
has_command_for() {
    local c cmds=""
    case "$1" in
        ripgrep) cmds="rg" ;;
        fd-find) cmds="fd fdfind" ;;
        bat)     cmds="bat batcat" ;;
        eza | tokei | gh) cmds="$1" ;;
    esac
    for c in $cmds; do command -v "$c" >/dev/null 2>&1 && return 0; done
    return 1
}

# グループの中で、まだ入っていないパッケージ（この OS に存在しないものは除く）
missing_in_group() {
    local pkgs p miss=() unavailable
    if [ "$1" = tools ]; then
        for p in $SHARED_TOOLS; do command -v "$p" >/dev/null 2>&1 || echo "$p"; done
        return 0
    fi
    pkgs=$(group_packages "$1") || return 1
    for p in $pkgs; do
        is_installed "$p" || has_command_for "$p" || miss+=("$p")
    done
    [ ${#miss[@]} -gt 0 ] || return 0
    unavailable=" $(unavailable_packages "${miss[@]}" | tr '\n' ' ')"
    for p in "${miss[@]}"; do
        case "$unavailable" in *" $p "*) ;; *) echo "$p" ;; esac
    done
}

# 複数グループの不足を、重複なしで 1 行にまとめる
missing_all() {
    local g
    for g in "$@"; do missing_in_group "$g"; done | awk '!seen[$0]++' | tr '\n' ' ' | sed 's/ $//'
}

# --- 引数 ---
MODE=install
SELECTED=""
CHSH_USERS=()
while [ $# -gt 0 ]; do
    case "$1" in
        --check)        MODE=check ;;
        --list-missing) MODE=list ;;
        --groups)       SELECTED="$2"; shift ;;
        --groups=*)     SELECTED="${1#--groups=}" ;;
        --chsh)         CHSH_USERS+=("$2"); shift ;;
        --chsh=*)       CHSH_USERS+=("${1#--chsh=}") ;;
        -h | --help)    sed -n '2,29p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *)              echo "不明なオプション: $1" >&2; exit 2 ;;
    esac
    shift
done
[ -n "$SELECTED" ] || SELECTED="$ALL_GROUPS"
for g in $SELECTED; do group_packages "$g" >/dev/null || exit 2; done

if ! command -v dpkg-query >/dev/null 2>&1; then
    # Ubuntu / Debian 以外。調べられないので「不足なし」として扱い、install だけはエラーにする
    case "$MODE" in
        list)  exit 0 ;;
        check) echo "ℹ️  dpkg が無いので、システムパッケージの確認はスキップします（Ubuntu / Debian 以外）"; exit 0 ;;
        *)     echo "❌ apt が使えない OS です。README の一覧を見て、同じものを手動で入れてください" >&2; exit 1 ;;
    esac
fi

# shellcheck disable=SC2086
case "$MODE" in
    list)
        missing_all $SELECTED
        echo
        exit 0
        ;;
    check)
        echo "=== 全ユーザーで共有するものの確認（管理者が入れるもの）==="
        short_groups=""
        for g in $SELECTED; do
            m=$(missing_in_group "$g" | tr '\n' ' ' | sed 's/ $//')
            if [ -z "$m" ]; then
                printf '  ✅ %-7s すべて入っています\n' "$g"
            else
                printf '  ❌ %-7s 不足: %s\n' "$g" "$m"
                printf '             → %s\n' "$(group_impact "$g")"
                short_groups="$short_groups $g"
            fi
        done
        short_groups="${short_groups# }"
        [ -n "$short_groups" ] || exit 0
        apt_groups=$(echo " $short_groups " | sed 's/ tools / /; s/^ *//; s/ *$//')
        echo ""
        echo "これらを入れるには管理者権限（sudo）が必要です。"
        case " $short_groups " in
            *" tools "*)
                # /usr/local/bin に置くツールは apt では入らないので、スクリプトだけを案内する
                echo "管理者（sudo が使えるアカウント）に、次のコマンドを実行してもらってください。"
                echo "（dotfiles のクローンは不要。apt パッケージと、/usr/local/bin に置くツールが入ります）"
                echo ""
                echo "     bash <(curl -fsSL $REPO_RAW/setup-admin.sh) --groups \"$short_groups\""
                ;;
            *)
                all_missing=$(missing_all $apt_groups)
                echo "管理者（sudo が使えるアカウント）に、次の A か B のどちらかを実行してもらってください。"
                echo ""
                echo "  A) 不足しているものだけを入れるコマンド"
                echo "     sudo apt-get update && sudo apt-get install -y $all_missing"
                echo ""
                echo "  B) スクリプトで入れる（入るものは A と同じ。dotfiles のクローンは不要）"
                echo "     bash <(curl -fsSL $REPO_RAW/setup-admin.sh) --groups \"$short_groups\""
                ;;
        esac
        echo ""
        echo "入れてもらったあと、自分のアカウントでもう一度 install.sh を実行すると、残りが入ります。"
        exit 1
        ;;
esac

# --- ここから install（sudo を使う） ---
if ! command -v apt-get >/dev/null 2>&1; then
    echo "❌ apt-get がありません" >&2
    exit 1
fi
if [ "$(id -u)" -eq 0 ]; then
    SUDO=""
elif command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
else
    echo "❌ sudo がありません。root で実行してください" >&2
    exit 1
fi

APT_GROUPS=$(echo " $SELECTED " | sed 's/ tools / /; s/^ *//; s/ *$//')
WANT_TOOLS=""
case " $SELECTED " in *" tools "*) WANT_TOOLS=1 ;; esac
rc=0

# gh は GitHub 公式の apt リポジトリから入れる（Ubuntu のものは古い）。
# 登録に失敗しても止めない（そのときは Ubuntu の gh が入る）。
add_gh_repo() {
    [ -f /etc/apt/sources.list.d/github-cli.list ] && return 0
    command -v curl >/dev/null 2>&1 || return 0
    echo "GitHub CLI の apt リポジトリを登録中..."
    local key
    key=$(mktemp)
    if curl -fsSL -o "$key" https://cli.github.com/packages/githubcli-archive-keyring.gpg; then
        $SUDO mkdir -p -m 755 /etc/apt/keyrings
        $SUDO install -m 644 "$key" /etc/apt/keyrings/githubcli-archive-keyring.gpg
        echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
            | $SUDO tee /etc/apt/sources.list.d/github-cli.list >/dev/null
    else
        echo "⚠️  リポジトリを登録できませんでした（Ubuntu の gh を使います）"
    fi
    rm -f "$key"
}

if [ -n "$APT_GROUPS" ]; then
    echo "=== apt パッケージのインストール（グループ: $APT_GROUPS）==="
    # shellcheck disable=SC2086
    if [ -z "$(missing_all $APT_GROUPS)" ] && apt_lists_present; then
        echo "✅ 必要なパッケージは、すべて入っています"
    else
        echo "（ここで sudo のパスワードを聞かれることがあります）"
        case " $APT_GROUPS " in
            *" cli "*) is_installed gh || add_gh_repo ;;
        esac
        echo "パッケージ一覧を更新中..."
        $SUDO apt-get update -qq || echo "⚠️  apt-get update に失敗しました（そのまま続けます）"

        # 一覧を更新したあとで、もう一度調べる（この OS に無いパッケージは missing から外れる）
        # shellcheck disable=SC2086
        to_install=$(missing_all $APT_GROUPS)
        # この OS に無いものを知らせる
        for g in $APT_GROUPS; do
            for p in $(group_packages "$g"); do
                { is_installed "$p" || has_command_for "$p"; } && continue
                case " $to_install " in *" $p "*) ;; *) echo "ℹ️  $p はこの OS の apt に無いので、スキップします" ;; esac
            done
        done | awk '!seen[$0]++'

        if [ -z "$to_install" ]; then
            echo "✅ 必要なパッケージは、すべて入っています"
        else
            echo "インストール: $to_install"
            # shellcheck disable=SC2086
            if ! $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y $to_install; then
                # 1 個の問題で全部が入らないのを避けるため、1 個ずつ入れ直す
                echo "⚠️  まとめてのインストールに失敗したので、1 個ずつ入れます"
                for p in $to_install; do
                    is_installed "$p" && continue
                    $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y "$p" >/dev/null 2>&1 \
                        || { echo "  ❌ $p を入れられませんでした"; rc=1; }
                done
            fi
        fi
    fi
fi

# --- /usr/local/bin に置くツール（tools グループ） ---
if [ -n "$WANT_TOOLS" ]; then
    echo ""
    echo "=== 共有ツールのインストール（置き場所: $SHARED_BIN_DIR）==="
    tools_missing=$(missing_in_group tools | tr '\n' ' ')
    if [ -z "$tools_missing" ]; then
        echo "✅ 共有ツールは、すべて入っています"
    else
        # 各ツールの入れ方は scripts/install-<名前>.sh にある。クローンの中から実行されたなら
        # それを使い、単体で実行されたなら、リポジトリを一時フォルダに取ってくる。
        SELF_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd || true)"
        TMP_REPO=""
        if [ -n "$SELF_DIR" ] && [ -f "$SELF_DIR/scripts/install-starship.sh" ]; then
            REPO_DIR="$SELF_DIR"
        else
            TMP_REPO=$(mktemp -d)
            echo "インストール用のスクリプトを取得中..."
            if curl -fsSL "$REPO_TARBALL" | tar xz -C "$TMP_REPO" --strip-components=1; then
                REPO_DIR="$TMP_REPO"
            else
                echo "❌ スクリプトを取得できませんでした: $REPO_TARBALL"
                REPO_DIR=""
                rc=1
            fi
        fi
        if [ -n "$REPO_DIR" ]; then
            for t in $tools_missing; do
                # DOTFILES_BIN_ONLY=1: バイナリだけを置く（実行した管理者のホームに設定のリンクを作らない）
                if env INSTALL_DIR="$SHARED_BIN_DIR" DOTFILES_BIN_ONLY=1 DOTFILES_SUDO=1 DOTFILES_SYSTEM_DONE=1 \
                    bash "$REPO_DIR/scripts/install-$t.sh" >"/tmp/dotfiles-admin-$t.log" 2>&1 \
                    && [ -x "$SHARED_BIN_DIR/$t" ]; then
                    echo "  ✅ $t"
                else
                    echo "  ❌ $t を入れられませんでした（ログ: /tmp/dotfiles-admin-$t.log）"
                    rc=1
                fi
            done
        fi
        [ -z "$TMP_REPO" ] || rm -rf "$TMP_REPO"
    fi
fi

for u in ${CHSH_USERS[@]+"${CHSH_USERS[@]}"}; do
    zsh_path=$(command -v zsh || true)
    if [ -z "$zsh_path" ]; then
        echo "❌ zsh が無いので、$u のログインシェルを変えられません"; rc=1
    elif $SUDO chsh -s "$zsh_path" "$u"; then
        echo "✅ $u のログインシェルを $zsh_path に変えました（次のログインから有効）"
    else
        echo "❌ $u のログインシェルを変えられませんでした"; rc=1
    fi
done

echo ""
if [ $rc -eq 0 ]; then
    echo "✅ システム側の準備ができました"
else
    echo "⚠️  一部を入れられませんでした（上の表示を確認してください）"
fi
echo "次に、各ユーザーが自分のアカウントで次を実行します（sudo は不要）:"
echo "  bash <(curl -fsSL $REPO_RAW/setup.sh)"
exit $rc
