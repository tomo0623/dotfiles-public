#!/bin/bash
# Dotfiles統合セットアップスクリプト
# 機械学習開発環境を一発で構築

#
# 使い方:
#   bash install.sh                  ホスト: メニューを表示 / コンテナ: 自動で非対話セットアップ
#   bash install.sh --select 7       メニューを出さずに番号を指定（スペース区切りの名前も可: "fzf starship"）
#   bash install.sh --container      コンテナ用の動作を強制（ホスト上での確認用）
#   bash install.sh --host           ホスト用の動作を強制
#
# コンテナ（VS Code Dev Containers の dotfiles 機能など）では、次のように動く:
#   - 入力を一切求めない
#   - sudo・apt・chsh を使わない（バイナリは ~/.local/bin に置く）
#   - ~/.gitconfig に触らない（Dev Containers がホストからコピーした設定と認証を残す）
#   - 一部のツールの導入に失敗しても、最後まで進めて終了コード 0 で終わる

set -e

SELECT=""
while [ $# -gt 0 ]; do
    case "$1" in
        --container) export DOTFILES_ENV=container ;;
        --host)      export DOTFILES_ENV=host ;;
        --select)    SELECT="$2"; shift ;;
        --select=*)  SELECT="${1#--select=}" ;;
        -h|--help)   sed -n '2,16p' "$0"; exit 0 ;;
        *)           echo "不明なオプション: $1" >&2; exit 1 ;;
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
        print_info "zsh が無いので Oh My Zsh はスキップします（zsh はイメージ側で入れてください）"
    fi

}

# ホストの基本セットアップ
setup_basic() {
    print_header "基本セットアップ（ホスト）"

    # 必須パッケージのインストール
    if ! command -v zsh &> /dev/null || ! command -v git &> /dev/null; then
        print_info "必須パッケージをインストール中..."
        sudo apt update
        sudo apt install -y zsh git curl wget
    fi

    setup_shell

    backup_if_exists ".gitconfig"
    ln -sf "$DOTFILES_DIR/gitconfig" "$HOME/.gitconfig"

    # デフォルトシェルをzshに変更
    if [ "$SHELL" != "$(which zsh)" ]; then
        print_info "デフォルトシェルをzshに変更中..."
        chsh -s $(which zsh)
    fi

    print_success "基本セットアップ完了"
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
    echo "3) + Rust"
    echo "4) + C/C++ 開発環境"
    echo "5) + Python開発環境（uv）"
    echo "6) + AI Tools（Claude Code）※オプション"
    echo "7) + Shell Tools（Atuin, Zoxide, fzf, Starship, lazygit, gh, Zellij, Yazi）"
    echo "8) + 機械学習・データツール（JupyterLab, marimo, DuckDB, Typst）"
    echo "9) すべてインストール（推奨・AI Tools は途中で確認）"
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

    # 基本セットアップ（常に実行）
    setup_basic

    # 選択に応じて追加セットアップ
    case $choice in
        1)
            print_info "基本設定のみのセットアップが完了しました"
            ;;
        2)
            bash "$SCRIPTS_DIR/install-node.sh"
            ;;
        3)
            bash "$SCRIPTS_DIR/install-c-cpp.sh"
            bash "$SCRIPTS_DIR/install-rust.sh"
            ;;
        4)
            bash "$SCRIPTS_DIR/install-c-cpp.sh"
            ;;
        5)
            bash "$SCRIPTS_DIR/install-python.sh"
            ;;
        6)
            bash "$SCRIPTS_DIR/install-claude-code.sh"
            ;;
        7)
            bash "$SCRIPTS_DIR/install-fzf.sh"
            bash "$SCRIPTS_DIR/install-atuin.sh"
            bash "$SCRIPTS_DIR/install-zoxide.sh"
            bash "$SCRIPTS_DIR/install-starship.sh"
            bash "$SCRIPTS_DIR/install-lazygit.sh"
            bash "$SCRIPTS_DIR/install-gh.sh"
            bash "$SCRIPTS_DIR/install-zellij.sh"
            bash "$SCRIPTS_DIR/install-yazi.sh"
            ;;
        8)
            bash "$SCRIPTS_DIR/install-python.sh"
            bash "$SCRIPTS_DIR/install-ml-tools.sh"
            bash "$SCRIPTS_DIR/install-marimo.sh"
            bash "$SCRIPTS_DIR/install-duckdb.sh"
            bash "$SCRIPTS_DIR/install-typst.sh"
            ;;
        9)
            ai_choice=n
            [ -t 0 ] && read -p "AI Tools（Claude Code）もインストールしますか？ [y/N]: " ai_choice
            print_info "全コンポーネントをインストール中..."
            all_args=()
            [[ "$ai_choice" =~ ^[Yy]$ ]] && all_args+=(--with-ai)
            if ! bash "$SCRIPTS_DIR/install-all.sh" "${all_args[@]}"; then
                print_error "一部のツールのインストールに失敗しました（上の一覧を確認してください）"
            fi
            ;;
        c|C)
            if [ -z "$custom_choice" ]; then
                echo ""
                echo "インストールするものを選択してください（スペース区切り）："
                echo "  node rust cpp python"
                echo "  claude   （AI Tools・オプション）"
                echo "  fzf atuin zoxide starship lazygit gh zellij yazi"
                echo "  ml marimo duckdb typst"
                read -p "選択: " custom_choice
            fi

            for item in $custom_choice; do
                case $item in
                    node)     bash "$SCRIPTS_DIR/install-node.sh" ;;
                    rust)     bash "$SCRIPTS_DIR/install-c-cpp.sh"
                              bash "$SCRIPTS_DIR/install-rust.sh" ;;
                    cpp)      bash "$SCRIPTS_DIR/install-c-cpp.sh" ;;
                    python)   bash "$SCRIPTS_DIR/install-python.sh" ;;
                    claude)   bash "$SCRIPTS_DIR/install-claude-code.sh" ;;
                    *)        print_error "不明な名前です: $item" ;;
                    fzf)      bash "$SCRIPTS_DIR/install-fzf.sh" ;;
                    atuin)    bash "$SCRIPTS_DIR/install-atuin.sh" ;;
                    zoxide)   bash "$SCRIPTS_DIR/install-zoxide.sh" ;;
                    starship) bash "$SCRIPTS_DIR/install-starship.sh" ;;
                    lazygit)  bash "$SCRIPTS_DIR/install-lazygit.sh" ;;
                    gh)       bash "$SCRIPTS_DIR/install-gh.sh" ;;
                    zellij)   bash "$SCRIPTS_DIR/install-zellij.sh" ;;
                    yazi)     bash "$SCRIPTS_DIR/install-yazi.sh" ;;
                    ml)       bash "$SCRIPTS_DIR/install-python.sh"
                              bash "$SCRIPTS_DIR/install-ml-tools.sh" ;;
                    marimo)   bash "$SCRIPTS_DIR/install-marimo.sh" ;;
                    duckdb)   bash "$SCRIPTS_DIR/install-duckdb.sh" ;;
                    typst)    bash "$SCRIPTS_DIR/install-typst.sh" ;;
                esac
            done
            ;;
        *)
            print_error "無効な選択です"
            exit 1
            ;;
    esac

    echo ""
    echo "========================================="
    print_success "セットアップ完了！"
    echo "========================================="
    echo ""
    [ -d "$BACKUP_DIR" ] && echo "バックアップ: $BACKUP_DIR"
    echo ""
    echo "次のステップ："
    echo "1. ログアウトして再ログイン（シェル変更を反映）"
    echo "2. または 'zsh' を実行して新しいシェルを開始"
    echo "3. 'source ~/.zshrc' で設定を再読み込み"
    echo ""
}

# スクリプト実行
main
