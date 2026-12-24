#!/bin/bash
# =============================================================================
# tests/test-host.sh - ホスト用のセットアップを、本物のコンテナの中で最後まで動かして確かめる
#
#   bash tests/test-host.sh user     管理者権限の無いアカウント（sudo グループに入っていない。apt は base グループだけ入っている）
#   bash tests/test-host.sh admin    管理者のアカウント（sudo グループ。パスワードなしで sudo できる）
#   bash tests/test-host.sh request  管理者に入れてもらったあとの一般アカウント
#                                    （root が setup-admin.sh を実行 → 一般アカウントが install.sh を実行）
#
# 環境変数:
#   IMAGE=ubuntu:24.04        試す OS（ubuntu:22.04 / ubuntu:26.04 など）
#   SELECT=9                  install.sh --select に渡す選択（既定は「すべて」。"fzf gh" のように名前でも可）
#   LOG=/path/to/file         install.sh の出力を、このファイルにも残す
#
# 確かめること:
#   user    終了コード 0 / sudo を一度も呼ばない / 管理者への依頼文が出る /
#           アカウントごとに持つ道具（uv・Node.js など）が PATH にある / 共有のツールをホームに入れていない /
#           dotfiles に差分が出ない
#   admin   終了コード 0 / 共有のものの不足が残らない / 全ツールが PATH にある /
#           共有のツールが /usr/local/bin にある / dotfiles に差分が出ない
#   request 終了コード 0 / sudo を一度も呼ばない / 依頼文が出ない / 全ツールが PATH にある
#
# 「すべて」を選ぶと、AI Tools と Rust も入れる（--with-ai --with-rust）。
# Rust のツールをソースからビルドするので、admin と request は 10〜20 分かかる。
# 実際のホームディレクトリには触らない。コンテナの中は「コンテナ」と判定されるので、
# DOTFILES_ENV=host を付けてホスト用の動作にしている。
# =============================================================================
set -euo pipefail

MODE="${1:-}"
case "$MODE" in user | admin | request) ;; *) sed -n '2,24p' "$0"; exit 2 ;; esac

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="${IMAGE:-ubuntu:24.04}"
SELECT="${SELECT:-9}"
LOG="${LOG:-/dev/null}"

# shellcheck disable=SC2016
INNER='
set -u
MODE=$1; SELECT=$2
export DOTFILES_ENV=host DEBIAN_FRONTEND=noninteractive TERM=xterm
fail=0
ok() { echo "  ✅ $1"; }
ng() { echo "  ❌ $1"; fail=1; }

cp -r /src ~/dotfiles
git -C ~/dotfiles add -A >/dev/null
git -C ~/dotfiles -c user.name=t -c user.email=t@example.com commit -qm snapshot --allow-empty

args=(--select "$SELECT")
[ "$SELECT" = 9 ] && args+=(--with-ai --with-rust)
rc=0
bash ~/dotfiles/install.sh "${args[@]}" </dev/null >/tmp/install.log 2>&1 || rc=$?
cat /tmp/install.log >/log 2>/dev/null || true

echo "--- install.sh の最後の報告 ---"
sed -n "/^=========================================$/,\$p" /tmp/install.log | head -60
echo "--- 確認 ---"
[ $rc -eq 0 ] && ok "install.sh: 終了コード 0" || ng "install.sh: 終了コード $rc"
[ -z "$(git -C ~/dotfiles status --porcelain)" ] && ok "dotfiles に差分が無い" \
    || ng "dotfiles が書き換わった: $(git -C ~/dotfiles status --porcelain | head -3)"
[ "$(readlink ~/.zshrc)" = "$HOME/dotfiles/zshrc" ] && ok ".zshrc がリンクされた" || ng ".zshrc のリンクが無い"

# 選択から、入っているはずのコマンドを決める
user_cmds=""; sys_cmds=""
has() { [ "$SELECT" = 9 ] || case " $SELECT " in *" $1 "*) true ;; *) false ;; esac; }
has node     && user_cmds="$user_cmds node npm pnpm"
has python   && user_cmds="$user_cmds uv pyenv poetry ipython ruff"
has claude   && user_cmds="$user_cmds claude"
has ml       && user_cmds="$user_cmds jupyter-lab"
has marimo   && user_cmds="$user_cmds marimo"
for c in fzf atuin zoxide; do
    has $c && user_cmds="$user_cmds $c"
done
# 共有のもの（管理者が入れる）
shared_tools=""
for c in starship lazygit zellij yazi duckdb typst; do
    has $c && shared_tools="$shared_tools $c"
done
sys_cmds="$shared_tools"
has gh       && sys_cmds="$sys_cmds gh"
has cli      && sys_cmds="$sys_cmds rg fdfind batcat"
has rust     && sys_cmds="$sys_cmds rustc cargo cargo-watch"
has cpp      && sys_cmds="$sys_cmds gcc g++ clang cmake ninja protoc ccache"
has ml       && sys_cmds="$sys_cmds htop nvtop tmux"

# ZSHRC_LOADED=1: 起動時のあいさつ文を出さない
missing_of() { ZSHRC_LOADED=1 zsh -i -c "for c in $*; do command -v \$c >/dev/null || printf \"%s \" \$c; done" 2>/dev/null; }

m=$(missing_of $user_cmds)
[ -z "$m" ] && ok "アカウントごとに持つ道具が PATH にある（$(echo $user_cmds | wc -w) 個）" || ng "PATH に無いツール: $m"
in_home=""
for c in $shared_tools gh; do [ -e "$HOME/.local/bin/$c" ] && in_home="$in_home $c"; done
[ -z "$in_home" ] && ok "共有のツールをホームに入れていない" || ng "ホームに入った共有のツール:$in_home"

leftover=$(bash ~/dotfiles/setup-admin.sh --list-missing)
if [ "$MODE" = user ]; then
    [ -s /tmp/sudo.log ] && ng "sudo が呼ばれた: $(head -3 /tmp/sudo.log | tr "\n" ";")" || ok "sudo は一度も呼ばれていない"
    grep -q "管理者（sudo が使えるアカウント）に" /tmp/install.log \
        && ok "管理者への依頼文が出ている" || ng "管理者への依頼文が出ていない"
    if [ -n "$sys_cmds" ]; then
        grep -q "管理者の対応を待っているもの" /tmp/install.log \
            && ok "apt が要るものは「管理者の対応待ち」として報告された" || ng "「管理者の対応待ち」の報告が無い"
    fi
else
    if [ "$MODE" = request ]; then
        [ -s /tmp/sudo.log ] && ng "sudo が呼ばれた: $(head -3 /tmp/sudo.log | tr "\n" ";")" || ok "sudo は一度も呼ばれていない"
        grep -q "管理者（sudo が使えるアカウント）に" /tmp/install.log \
            && ng "依頼文が出ている（不足は無いはず）" || ok "管理者への依頼文は出ていない"
    fi
    [ "$SELECT" != 9 ] || { [ -z "$leftover" ] && ok "共有のものの不足が残っていない" || ng "共有のものの不足: $leftover"; }
    m=$(missing_of $sys_cmds)
    [ -z "$m" ] && ok "共有のツールと Rust が PATH にある（$(echo $sys_cmds | wc -w) 個）" || ng "PATH に無いツール: $m"
    not_shared=""
    for c in $shared_tools; do [ -x "/usr/local/bin/$c" ] || not_shared="$not_shared $c"; done
    [ -z "$not_shared" ] && ok "共有のツールが /usr/local/bin にある" || ng "/usr/local/bin に無い:$not_shared"
fi
[ $fail -eq 0 ] && echo "=== すべて OK ===" || { echo "=== 失敗あり ==="; echo "--- ログの中の失敗 ---"; grep -n "❌\|失敗" /tmp/install.log | head -20; }
exit $fail
'

# shellcheck disable=SC2016
ROOT_SETUP='
set -e
MODE=$1; SELECT=$2; INNER=$3
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
# 管理者が base グループ（zsh・git・curl など）だけを入れてある PC、という想定
bash /src/setup-admin.sh --groups base >/tmp/admin-base.log 2>&1 || { tail -20 /tmp/admin-base.log; exit 1; }
id tester >/dev/null 2>&1 || useradd -m -s /bin/bash tester
touch /log; chmod 666 /log
case "$MODE" in
    admin)
        apt-get install -y -qq sudo >/dev/null
        usermod -aG sudo tester
        echo "tester ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/tester
        ;;
    user | request)
        # 呼ばれたら記録して失敗する、偽の sudo
        printf "#!/bin/sh\necho \"sudo \$*\" >> /tmp/sudo.log\nexit 1\n" > /usr/local/bin/sudo
        chmod +x /usr/local/bin/sudo
        ;;
esac
if [ "$MODE" = request ]; then
    echo "=== 管理者（root）が setup-admin.sh を実行 ==="
    bash /src/setup-admin.sh >/tmp/admin.log 2>&1 || { tail -30 /tmp/admin.log; exit 1; }
    tail -4 /tmp/admin.log
fi
echo "=== アカウント tester（$MODE）が install.sh --select \"$SELECT\" を実行 ==="
su tester -c "bash -c \"\$0\" inner \"$MODE\" \"$SELECT\"" -- "$INNER"
'

echo "=== $IMAGE / モード: $MODE / 選択: $SELECT ==="
log_mount=()
if [ "$LOG" != /dev/null ]; then
    : > "$LOG"
    log_mount=(-v "$LOG":/log)
fi
docker run --rm -v "$DOTFILES_DIR":/src:ro ${log_mount[@]+"${log_mount[@]}"} "$IMAGE" \
    bash -c "$ROOT_SETUP" root "$MODE" "$SELECT" "$INNER"
