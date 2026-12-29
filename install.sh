#!/bin/bash
# Dotfiles統合セットアップスクリプト
# 機械学習開発環境を一発で構築

#
# 使い方:
#   bash install.sh                  ホスト: メニューを表示 / コンテナ: 自動で非対話セットアップ
#   bash install.sh --select 7       メニューを出さずに番号を指定（スペース区切りの名前も可: "fzf starship"）
#   bash install.sh --with-ai        「9) すべて」で、確認せずに AI Tools（Claude Code）も入れる
#   bash install.sh --with-rust      「9) すべて」で、確認せずに Rust も入れる
#   bash install.sh --tools-only     基本セットアップ（リンク・Oh My Zsh・シェル変更）を飛ばし、ツールだけ入れる
#   bash install.sh --no-sudo        sudo を使わない（管理者のアカウントでも、一般ユーザーと同じ動作にする）
#   bash install.sh --sudo           sudo を使う（sudo グループに入っていないが sudo できるアカウント用）
#   bash install.sh --container      コンテナ用の動作を強制（ホスト上での確認用）
#   bash install.sh --host           ホスト用の動作を強制
#
# 全ユーザーで共有するもの（apt パッケージと /usr/local/bin のツール）は管理者が入れる。
# それは setup-admin.sh にまとめてある。
#   管理者のアカウント: 不足している共有のものを、このスクリプトが setup-admin.sh を呼んで入れる
#   一般のアカウント:   sudo を使わない。個人の設定と、アカウントごとに持つ道具（uv・Node.js など）を
#                       入れ、最後に「不足しているもの」と「管理者に頼むコマンド」を表示する
#
# コンテナ（VS Code Dev Containers の dotfiles 機能など）では、次のように動く:
#   - 入力を一切求めない
#   - sudo・apt・chsh を使わない
#   - ~/.gitconfig に触らない（Dev Containers がホストからコピーした設定と認証を残す）
#   - 一部のツールの導入に失敗しても、最後まで進めて終了コード 0 で終わる

set -e

SELECT=""
WITH_AI=""
WITH_RUST=""
TOOLS_ONLY=""
while [ $# -gt 0 ]; do
    case "$1" in
        --container)  export DOTFILES_ENV=container ;;
        --host)       export DOTFILES_ENV=host ;;
        --no-sudo)    export DOTFILES_SUDO=0 ;;
        --sudo)       export DOTFILES_SUDO=1 ;;
        --with-ai)    WITH_AI=1 ;;
        --with-rust)  WITH_RUST=1 ;;
        --tools-only) TOOLS_ONLY=1 ;;
        --select)     SELECT="$2"; shift ;;
        --select=*)   SELECT="${1#--select=}" ;;
        -h|--help)    sed -n '2,28p' "$0"; exit 0 ;;
        *)            echo "不明なオプション: $1" >&2; exit 1 ;;
    esac
    shift
done

# DOTFILES_DIR・DOTFILES_ENV・IN_CONTAINER・INSTALL_DIR と共通関数を読み込む
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

SCRIPTS_DIR="$DOTFILES_DIR/scripts"
BACKUP_DIR="$HOME/dotfiles_backup_$(date +%Y%m%d_%H%M%S)"

# コンテナで入れるシェルツール（DOTFILES_CONTAINER_TOOLS で変更できる）
CONTAINER_TOOLS="${DOTFILES_CONTAINER_TOOLS:-fzf starship zoxide atuin lazygit zellij yazi}"

# カラー出力
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ️  $1${NC}"
}

print_header() {
    echo -e "${BLUE}=== $1 ===${NC}"
}

# 既存の設定ファイルをバックアップ
backup_if_exists() {
    local file=$1
    if [ -f "$HOME/$file" ] || [ -L "$HOME/$file" ]; then
        # すでにこの dotfiles へのリンクなら、バックアップは要らない
        if [ -L "$HOME/$file" ] && [[ "$(readlink "$HOME/$file")" == "$DOTFILES_DIR/"* ]]; then
            return 0
        fi
        print_info "既存の $file をバックアップ中..."
        mkdir -p "$BACKUP_DIR"
        mv "$HOME/$file" "$BACKUP_DIR/"
    fi
}

# Oh My Zsh とプラグイン、zshrc / vimrc のリンク（ホストでもコンテナでも同じ）
setup_shell() {
    # シンボリックリンク作成
    # Oh My Zsh より先に張る: 先に ~/.zshrc を置いておけば、Oh My Zsh のインストーラーが
    # 自分のテンプレートで ~/.zshrc を作ることがない（--keep-zshrc）。
    print_info "設定ファイルのシンボリックリンクを作成中..."

    backup_if_exists ".zshrc"
    ln -sf "$DOTFILES_DIR/zshrc" "$HOME/.zshrc"

    backup_if_exists ".vimrc"
    ln -sf "$DOTFILES_DIR/vimrc" "$HOME/.vimrc"

    if command -v zsh &> /dev/null; then
        # Oh My Zshインストール
        # --unattended: 入力を求めず、chsh もしない / --keep-zshrc: 既存の ~/.zshrc を書き換えない
        if [ ! -d "$HOME/.oh-my-zsh" ]; then
            print_info "Oh My Zsh インストール中..."
            sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
        fi

        # Zshプラグインインストール
        print_info "Zsh プラグイン インストール中..."
        local custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
        if [ ! -d "$custom/plugins/zsh-autosuggestions" ]; then
            git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions \
                "$custom/plugins/zsh-autosuggestions"
        fi
        if [ ! -d "$custom/plugins/zsh-syntax-highlighting" ]; then
            git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting.git \
                "$custom/plugins/zsh-syntax-highlighting"
        fi
    else
        print_info "zsh が無いので Oh My Zsh はスキップします（コンテナならイメージ側で、ホストなら管理者が入れます）"
    fi

}

# ~/.gitconfig は、dotfiles へのリンクにしない。自分のファイル（Git の管理の外）にして、そこから、
# dotfiles の gitconfig（全員で同じにする設定）を読み込む。理由:
#   - 名前とメールアドレスを、公開のリポジトリに入れないため
#   - git lfs install などが ~/.gitconfig に書き足しても、dotfiles に差分が出ないため
#   - Dev Containers は、ホストの ~/.gitconfig をコンテナへコピーする。名前とメールアドレスが、このファイルに
#     直接書いてあれば、コンテナでも効く（別のファイルから読み込む形だと、そのファイルは、コンテナに届かない）
# 読み込む場所は、ホームからの相対（~/...）で書く。コンテナでは、ホームの場所が違うため。
GITCONFIG_NOTE=""
setup_gitconfig() {
    local shared="$DOTFILES_DIR/gitconfig"
    case "$shared" in
        "$HOME"/*) shared="~/${shared#"$HOME"/}" ;;
    esac
    if [ -L "$HOME/.gitconfig" ]; then
        if [[ "$(readlink "$HOME/.gitconfig")" == "$DOTFILES_DIR/"* ]]; then
            rm -f "$HOME/.gitconfig"        # 古い作り（dotfiles の gitconfig へのリンク）
        else
            backup_if_exists ".gitconfig"   # ほかの場所へのリンクは、退避する
        fi
    fi
    touch "$HOME/.gitconfig"
    if ! git config --global --get-all include.path 2>/dev/null | grep -qxF "$shared"; then
        git config --global --add include.path "$shared"
    fi
    if [ -z "$(git config --global user.name 2>/dev/null)" ] || [ -z "$(git config --global user.email 2>/dev/null)" ]; then
        GITCONFIG_NOTE="Git の名前とメールアドレスが、まだありません。git config --global user.name \"名前\" と git config --global user.email \"メールアドレス\" で入れてください"
    fi
}

# ホストの基本セットアップ（sudo は使わない。apt パッケージは prepare_system が先に処理する）
CHSH_NOTE=""
setup_basic() {
    print_header "基本セットアップ（ホスト）"

    setup_shell

    setup_gitconfig

    # デフォルトシェルをzshに変更
    # chsh は自分のパスワードで実行できる（sudo 不要）。ただし LDAP などで管理されたアカウントでは
    # 失敗することがあるので、失敗しても止めずに、最後に方法を案内する。
    local zsh_path login_shell
    zsh_path=$(command -v zsh || true)
    login_shell=$(getent passwd "$(id -un)" 2>/dev/null | cut -d: -f7)
    if [ -z "$zsh_path" ]; then
        CHSH_NOTE="zsh が入っていないので、ログインシェルは変えていません"
    elif [ "${login_shell:-$SHELL}" != "$zsh_path" ] && [ "${login_shell:-$SHELL}" != "/bin/zsh" ]; then
        print_info "デフォルトシェルをzshに変更中...（自分のパスワードを聞かれます）"
        if [ ! -t 0 ] || ! chsh -s "$zsh_path"; then
            CHSH_NOTE="ログインシェルを zsh に変えられませんでした"
        fi
    fi

    print_success "基本セットアップ完了"
}

# --- 選択とコンポーネントの対応 ---

# メニューの番号 → コンポーネント名の並び
components_for_choice() {
    case "$1" in
        1) echo "" ;;
        2) echo "node" ;;
        3) echo "cpp rust" ;;
        4) echo "cpp" ;;
        5) echo "python" ;;
        6) echo "claude" ;;
        7) echo "cli fzf atuin zoxide starship lazygit gh zellij yazi" ;;
        8) echo "python ml marimo duckdb typst" ;;
        9) echo "cpp ${WITH_RUST:+rust} node python ${WITH_AI:+claude} cli fzf atuin zoxide ml starship lazygit gh zellij yazi marimo typst duckdb" ;;
        *) return 1 ;;
    esac
}

ALL_COMPONENTS="node rust cpp python claude cli fzf atuin zoxide starship lazygit gh zellij yazi ml marimo duckdb typst"

# コンポーネント名 → スクリプト名
script_for() {
    case "$1" in
        cpp)    echo "install-c-cpp.sh" ;;
        ml)     echo "install-ml-tools.sh" ;;
        claude) echo "install-claude-code.sh" ;;
        *)      echo "install-$1.sh" ;;
    esac
}

# コンポーネント名 → 管理者が入れる共有のもののグループ（setup-admin.sh のグループ名）
groups_for() {
    case "$1" in
        cpp | rust) echo "cpp" ;;
        python)     echo "python" ;;
        ml)         echo "python ml" ;;
        cli | gh)   echo "cli" ;;
        yazi)       echo "tools extras" ;;
        starship | lazygit | zellij | duckdb | typst) echo "tools" ;;
    esac
}

# 重複を取り除く（順番は保つ）
uniq_words() {
    local w out=" "
    for w in "$@"; do
        case "$out" in *" $w "*) ;; *) out="$out$w " ;; esac
    done
    echo $out
}

# 共有のもの（apt パッケージと /usr/local/bin のツール）の準備。
# 管理者なら setup-admin.sh で入れる。一般のアカウントでは調べるだけ。
# 結果は SYSTEM_GROUPS（今回の選択で必要なグループ）に残し、最後の報告で使う。
SYSTEM_GROUPS="base"
prepare_system() {
    local c
    for c in "$@"; do SYSTEM_GROUPS="$SYSTEM_GROUPS $(groups_for "$c")"; done
    SYSTEM_GROUPS=$(uniq_words $SYSTEM_GROUPS)

    print_header "全ユーザーで共有するものの確認（apt パッケージと /usr/local/bin のツール）"
    if [ -z "$(missing_system_packages $SYSTEM_GROUPS)" ]; then
        print_success "必要なものは揃っています（$SYSTEM_GROUPS）"
    elif can_sudo; then
        print_info "不足しているものを入れます（管理者のアカウント。sudo のパスワードを聞かれます）"
        bash "$DOTFILES_DIR/setup-admin.sh" --groups "$SYSTEM_GROUPS" \
            || print_error "一部を入れられませんでした（続行します）"
    else
        print_info "不足しているものがあります: $(missing_system_packages $SYSTEM_GROUPS)"
        print_info "このアカウントは sudo を使えないので、個人の設定などを先に済ませて、最後に管理者への依頼文を表示します"
    fi
    # 各スクリプトには「apt の処理は済んだ」と伝える（二重に sudo や依頼文を出さない）
    export DOTFILES_SYSTEM_DONE=1

    # これが無いと何も始められない
    local c missing_cmd=""
    for c in git curl; do
        command -v "$c" &> /dev/null || missing_cmd="$missing_cmd $c"
    done
    if [ -n "$missing_cmd" ]; then
        print_error "次のコマンドが無いので、セットアップを始められません:$missing_cmd"
        echo ""
        bash "$DOTFILES_DIR/setup-admin.sh" --check --groups base || true
        exit 1
    fi
}

# コンテナのセットアップ（入力なし・sudo なし・apt なし・chsh なし・gitconfig に触らない）
setup_container() {
    print_header "コンテナ用セットアップ（非対話）"
    print_info "dotfiles: $DOTFILES_DIR"
    print_info "バイナリの置き場所: $INSTALL_DIR"

    setup_shell

    local failed=()
    for tool in $CONTAINER_TOOLS; do
        echo ""
        if [ ! -f "$SCRIPTS_DIR/install-$tool.sh" ]; then
            print_error "install-$tool.sh がありません"
            failed+=("$tool")
        elif ! bash "$SCRIPTS_DIR/install-$tool.sh"; then
            print_error "$tool のインストールに失敗しました（続行します）"
            failed+=("$tool")
        fi
    done

    # Claude Code は本体を入れず、個人設定のリンクだけ張る
    # （本体はチームの devcontainer.json の Feature が入れる）
    echo ""
    bash "$SCRIPTS_DIR/install-claude-code.sh" --config-only || failed+=("claude-config")

    echo ""
    echo "========================================="
    if [ ${#failed[@]} -eq 0 ]; then
        print_success "コンテナ用セットアップ完了"
    else
        print_info "完了（失敗: ${failed[*]}）。個別に再実行できます: bash $SCRIPTS_DIR/install-<名前>.sh"
    fi
    echo "========================================="
    echo "ターミナルで zsh を使うには、VS Code のユーザー設定に次を書きます:"
    echo '  "terminal.integrated.defaultProfile.linux": "zsh"'
    # dotfiles の失敗でコンテナの作成全体を失敗にしないよう、常に 0 で終わる
    return 0
}

# メインメニュー
show_menu() {
    clear
    echo "========================================="
    echo "  Dotfiles セットアップ"
    echo "  機械学習開発環境構築ツール"
    echo "========================================="
    echo ""
    echo "セットアップするコンポーネントを選択してください："
    echo ""
    echo "1) 基本設定のみ（zsh, vim, git）"
    echo "2) + Node.js & npm"
    echo "3) + Rust（Rust で開発する人向け）"
    echo "4) + C/C++ 開発環境"
    echo "5) + Python開発環境（uv）"
    echo "6) + AI Tools（Claude Code）※オプション"
    echo "7) + Shell Tools（rg/fd/bat/eza, Atuin, Zoxide, fzf, Starship, lazygit, gh, Zellij, Yazi）"
    echo "8) + 機械学習・データツール（JupyterLab, marimo, DuckDB, Typst）"
    echo "9) すべてインストール（推奨・AI Tools と Rust は途中で確認）"
    echo "c) カスタム選択"
    echo "0) 終了"
    echo ""
}

# メイン処理
main() {
    if [ -n "$IN_CONTAINER" ]; then
        setup_container
        exit 0
    fi

    local choice custom_choice=""
    if [ -n "$SELECT" ]; then
        # --select: 1 文字ならメニューの番号、それ以外はカスタム選択の名前として扱う
        if [[ "$SELECT" =~ ^[0-9]$ ]]; then
            choice="$SELECT"
        else
            choice=c
            custom_choice="$SELECT"
        fi
    elif [ ! -t 0 ]; then
        print_error "入力できる端末がありません。--select で選択を指定してください（例: bash install.sh --select 7）"
        exit 1
    else
        show_menu
        read -p "選択 [0-9/c]: " choice
        echo ""
    fi

    if [ "$choice" = 0 ]; then
        print_info "終了します"
        exit 0
    fi

    # 選択 → コンポーネントの並び
    local components="" item
    case $choice in
        9)
            if [ -z "$WITH_AI" ] && [ -t 0 ]; then
                local ai_choice=n
                read -p "AI Tools（Claude Code）もインストールしますか？ [y/N]: " ai_choice
                [[ "$ai_choice" =~ ^[Yy]$ ]] && WITH_AI=1
            fi
            if [ -z "$WITH_RUST" ] && [ -t 0 ]; then
                local rust_choice=n
                read -p "Rust（Rust で開発する人向け。ホームに約 1.5GB）もインストールしますか？ [y/N]: " rust_choice
                [[ "$rust_choice" =~ ^[Yy]$ ]] && WITH_RUST=1
            fi
            components=$(components_for_choice 9)
            ;;
        [1-8])
            components=$(components_for_choice "$choice")
            ;;
        c|C)
            if [ -z "$custom_choice" ]; then
                echo ""
                echo "インストールするものを選択してください（スペース区切り）："
                echo "  node rust cpp python"
                echo "  claude   （AI Tools・オプション）"
                echo "  cli   （rg・fd・bat・eza）"
                echo "  fzf atuin zoxide starship lazygit gh zellij yazi"
                echo "  ml marimo duckdb typst"
                read -p "選択: " custom_choice
            fi
            for item in $custom_choice; do
                case " $ALL_COMPONENTS " in
                    *" $item "*) ;;
                    *) print_error "不明な名前です: $item（使える名前: $ALL_COMPONENTS）"; exit 1 ;;
                esac
                case $item in
                    rust) components="$components cpp rust" ;;      # cargo のビルドに C コンパイラが要る
                    ml)   components="$components python ml" ;;
                    *)    components="$components $item" ;;
                esac
            done
            ;;
        *)
            print_error "無効な選択です"
            exit 1
            ;;
    esac
    components=$(uniq_words $components)

    # 1. 全ユーザーで共有するもの（管理者権限が要るのは、ここだけ）
    prepare_system $components

    # 2. 基本セットアップ（リンク・Oh My Zsh・ログインシェル）
    [ -n "$TOOLS_ONLY" ] || setup_basic

    # 3. 選んだツール。どれかが失敗しても残りを続け、最後にまとめて報告する
    local failed=() pending=() c rc
    for c in $components; do
        echo ""
        print_header "$c"
        rc=0
        bash "$SCRIPTS_DIR/$(script_for "$c")" || rc=$?
        if [ $rc -eq "$EXIT_PENDING" ]; then
            pending+=("$c")
        elif [ $rc -ne 0 ]; then
            print_error "$c のインストールに失敗しました（続行します）"
            failed+=("$c")
        fi
    done

    # 4. 報告
    echo ""
    echo "========================================="
    local need_admin=""
    [ -z "$(missing_system_packages $SYSTEM_GROUPS)" ] || need_admin=1
    if [ ${#failed[@]} -eq 0 ] && [ ${#pending[@]} -eq 0 ] && [ -z "$need_admin" ]; then
        print_success "セットアップ完了！"
    else
        print_info "セットアップは最後まで進みましたが、残っているものがあります"
    fi
    echo "========================================="
    [ -d "$BACKUP_DIR" ] && echo "バックアップ: $BACKUP_DIR"

    if [ ${#failed[@]} -gt 0 ]; then
        echo ""
        print_error "インストールに失敗したもの: ${failed[*]}"
        echo "   上のログを確認してください。直したあと、個別に入れ直せます（例）:"
        echo "   bash $DOTFILES_DIR/install.sh --tools-only --select \"${failed[*]}\""
    fi

    if [ -n "$need_admin" ]; then
        echo ""
        [ ${#pending[@]} -gt 0 ] && print_info "管理者の対応を待っているもの: ${pending[*]}"
        bash "$DOTFILES_DIR/setup-admin.sh" --check --groups "$SYSTEM_GROUPS" || true
        echo "  （この表示は、いつでも bash $DOTFILES_DIR/setup-admin.sh --check で出せます）"
    fi

    if [ -n "$CHSH_NOTE" ]; then
        echo ""
        print_info "$CHSH_NOTE"
        echo "   次のどちらかで zsh を使えます:"
        echo "   - 管理者に実行してもらう: sudo chsh -s /usr/bin/zsh $(id -un)"
        echo "   - 自分で ~/.bashrc の最後に次の 1 行を足す（端末を開くと bash から zsh に切り替わる）:"
        echo "       [ -t 1 ] && command -v zsh >/dev/null && exec zsh"
    fi
    if [ -n "$GITCONFIG_NOTE" ]; then
        echo ""
        print_info "$GITCONFIG_NOTE"
    fi

    echo ""
    echo "次のステップ："
    echo "1. ログアウトして再ログイン（シェル変更を反映）"
    echo "2. または 'zsh' を実行して新しいシェルを開始"
    echo "3. 'source ~/.zshrc' で設定を再読み込み"
    echo ""

    [ ${#failed[@]} -eq 0 ] || exit 1
}

# スクリプト実行
main
