#!/bin/bash
# =============================================================================
# tests/test-install.sh - install.sh が「コンテナで・入力なしで」最後まで動くかを確かめる
#
#   bash tests/test-install.sh            Docker なしで試す（空のホームと偽の sudo を使う）
#   bash tests/test-install.sh --docker   本物のコンテナ（ubuntu:24.04、一般ユーザー、sudo なし）で試す
#
# 確かめること:
#   1. 入力を求めずに終了コード 0 で終わる
#   2. sudo / apt / chsh を一度も呼ばない
#   3. ~/.gitconfig を書き換えない
#   4. dotfiles リポジトリの中身を書き換えない（インストーラーが ~/.zshrc に書き足していない）
#   5. zsh が起動し、各ツールが PATH にあり、ホスト専用の環境変数が入っていない
#
# どちらのモードも、ツール本体を GitHub などからダウンロードする（1〜2 分）。
# 実際のホームディレクトリには触らない。
# =============================================================================
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TOOLS="starship zoxide atuin fzf lazygit zellij yazi"

# コンテナの中（または偽のホーム）で実行する確認。$1 = dotfiles の場所
CHECK_SCRIPT='
fail=0
ok()   { echo "  ✅ $1"; }
ng()   { echo "  ❌ $1"; fail=1; }
D="$1"

[ "$(cat "$HOME/.gitconfig")" = "[user] name = Host User" ] && ok ".gitconfig はそのまま" || ng ".gitconfig が書き換わった"
[ "$(readlink "$HOME/.zshrc")" = "$D/zshrc" ] && ok ".zshrc がリンクされた" || ng ".zshrc のリンクが無い"
[ -z "$(ls -d "$HOME"/dotfiles_backup_* 2>/dev/null)" ] && ok "不要なバックアップフォルダが無い" || ng "バックアップフォルダができた"
[ -z "$(git -C "$D" status --porcelain 2>/dev/null)" ] && ok "dotfiles に差分が無い" || ng "dotfiles が書き換わった: $(git -C "$D" status --porcelain | head -3)"

out=$(DOTFILES_ENV=container TERM=xterm zsh -i -c "
    for c in '"$TOOLS"'; do command -v \$c >/dev/null || echo MISSING:\$c; done
    echo ENV=\$DOTFILES_ENV
    echo HOSTVARS=x\${CUDA_HOME}\${PYTHONPATH}\${CMAKE_USER_MAKE_RULES_OVERRIDE}x
    echo PATH1=\${path[1]}
" 2>/dev/null)
# エディタの Python 拡張は、ターミナルを開くと仮想環境の activate を自動で source する。
# dotfiles のエイリアスが activate の中の関数定義とぶつからないことを確かめる。
act=$(DOTFILES_ENV=container TERM=xterm zsh -i -c "
    printf \"deactivate () { :; }\\n\" > \$HOME/.activate-probe && source \$HOME/.activate-probe && echo ACTIVATE_OK
" 2>&1)
rm -f "$HOME/.activate-probe"
echo "$act" | grep -q "^ACTIVATE_OK" && ok "venv の activate と衝突するエイリアスが無い" || ng "venv の activate が失敗する: $(echo "$act" | grep -i error | head -1)"
echo "$out" | grep -q "^MISSING" && ng "PATH に無いツール: $(echo "$out" | grep MISSING | tr "\n" " ")" || ok "ツールがすべて PATH にある"
echo "$out" | grep -q "^ENV=container" && ok "コンテナと判定された" || ng "コンテナと判定されない"
echo "$out" | grep -q "^HOSTVARS=xx$" && ok "ホスト専用の環境変数が入っていない" || ng "ホスト専用の環境変数が入っている"
if [ -n "${EXPECT_VENV:-}" ]; then
    echo "$out" | grep -q "^PATH1=$EXPECT_VENV/bin" && ok "仮想環境が PATH の先頭" || ng "仮想環境が PATH の先頭でない: $(echo "$out" | grep PATH1)"
fi
exit $fail
'

if [ "${1:-}" = "--docker" ]; then
    echo "=== 本物のコンテナで確認（ubuntu:24.04、ユーザー ubuntu、sudo なし）==="
    # apt で入れているのは、チームのイメージが入れておく想定のもの（dotfiles は apt を使わない）
    docker run --rm -v "$DOTFILES_DIR":/src:ro -e TOOLS="$TOOLS" -e CHECK_SCRIPT="$CHECK_SCRIPT" ubuntu:24.04 bash -c '
        set -e
        export DEBIAN_FRONTEND=noninteractive
        apt-get update -qq && apt-get install -y -qq zsh git curl ca-certificates unzip file >/dev/null
        mkdir -p /opt/venv/bin
        su ubuntu -c "
            set -e
            cp -r /src ~/dotfiles
            git -C ~/dotfiles add -A >/dev/null && git -C ~/dotfiles -c user.name=t -c user.email=t@example.com commit -qm snapshot --allow-empty
            printf \"[user] name = Host User\" > ~/.gitconfig
            bash ~/dotfiles/install.sh </dev/null >/tmp/install.log 2>&1 || { tail -30 /tmp/install.log; exit 1; }
            echo \"install.sh: 終了コード 0\"
            EXPECT_VENV=/opt/venv bash -c \"\$CHECK_SCRIPT\" check ~/dotfiles
        "'
    exit $?
fi

echo "=== Docker なしで確認（空のホーム + 偽の sudo）==="
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/home" "$WORK/bin" "$WORK/venv/bin"
for c in sudo apt apt-get chsh; do
    printf '#!/bin/sh\necho "%s $*" >> "%s/forbidden.log"\nexit 1\n' "$c" "$WORK" > "$WORK/bin/$c"
    chmod +x "$WORK/bin/$c"
done
: > "$WORK/forbidden.log"
command cp -a "$DOTFILES_DIR" "$WORK/home/dotfiles"
# 作業中の変更も含めて「この時点の状態」を基準にし、インストール後に差分が出ないかを見る
git -C "$WORK/home/dotfiles" add -A >/dev/null
git -C "$WORK/home/dotfiles" -c user.name=t -c user.email=t@example.com commit -qm snapshot --allow-empty
printf '[user] name = Host User' > "$WORK/home/.gitconfig"

run() { env -i HOME="$WORK/home" PATH="$WORK/bin:/usr/bin:/bin" USER=tester TERM=xterm \
            DOTFILES_ENV=container UV_PROJECT_ENVIRONMENT="$WORK/venv" EXPECT_VENV="$WORK/venv" "$@"; }

if ! run bash "$WORK/home/dotfiles/install.sh" </dev/null >"$WORK/install.log" 2>&1; then
    tail -30 "$WORK/install.log"
    echo "❌ install.sh が失敗しました"
    exit 1
fi
echo "install.sh: 終了コード 0"
rc=0
if [ -s "$WORK/forbidden.log" ]; then
    echo "  ❌ 使ってはいけないコマンドが呼ばれた:"; sed 's/^/     /' "$WORK/forbidden.log"; rc=1
else
    echo "  ✅ sudo / apt / chsh は呼ばれていない"
fi
run bash -c "$CHECK_SCRIPT" check "$WORK/home/dotfiles" || rc=1
[ $rc -eq 0 ] && echo "=== すべて OK ===" || echo "=== 失敗あり ==="
exit $rc
