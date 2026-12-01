#!/bin/bash
# Dotfiles統合セットアップスクリプト
# 機械学習開発環境を一発で構築

set -e

DOTFILES_DIR="$HOME/dotfiles"
SCRIPTS_DIR="$DOTFILES_DIR/scripts"
BACKUP_DIR="$HOME/dotfiles_backup_$(date +%Y%m%d_%H%M%S)"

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

# バックアップディレクトリ作成
mkdir -p "$BACKUP_DIR"

# 既存の設定ファイルをバックアップ
backup_if_exists() {
    local file=$1
    if [ -f "$HOME/$file" ] || [ -L "$HOME/$file" ]; then
        print_info "既存の $file をバックアップ中..."
        mv "$HOME/$file" "$BACKUP_DIR/"
    fi
}

# 基本セットアップ関数
setup_basic() {
    print_header "基本セットアップ"
    
    # 必須パッケージのインストール
    if ! command -v zsh &> /dev/null || ! command -v git &> /dev/null; then
        print_info "必須パッケージをインストール中..."
        sudo apt update
        sudo apt install -y zsh git curl wget
    fi

    # Oh My Zshインストール
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        print_info "Oh My Zsh インストール中..."
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    fi

    # シンボリックリンク作成
    print_info "設定ファイルのシンボリックリンクを作成中..."
    
    backup_if_exists ".zshrc"
    ln -sf "$DOTFILES_DIR/zshrc" "$HOME/.zshrc"
    
    backup_if_exists ".vimrc"
    ln -sf "$DOTFILES_DIR/vimrc" "$HOME/.vimrc"
    
    backup_if_exists ".gitconfig"
    ln -sf "$DOTFILES_DIR/gitconfig" "$HOME/.gitconfig"

    # Zshプラグインインストール
    print_info "Zsh プラグイン インストール中..."
    
    # zsh-autosuggestions
    if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions" ]; then
        git clone https://github.com/zsh-users/zsh-autosuggestions \
            ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
    fi
    
    # zsh-syntax-highlighting
    if [ ! -d "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting" ]; then
        git clone https://github.com/zsh-users/zsh-syntax-highlighting.git \
            ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
    fi

    # デフォルトシェルをzshに変更
    if [ "$SHELL" != "$(which zsh)" ]; then
        print_info "デフォルトシェルをzshに変更中..."
        chsh -s $(which zsh)
    fi

    print_success "基本セットアップ完了"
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
    show_menu
    read -p "選択 [0-9/c]: " choice
    echo ""

    # 基本セットアップ（常に実行）
    setup_basic

    # 選択に応じて追加セットアップ
    case $choice in
        0)
            print_info "終了します"
            exit 0
            ;;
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
            bash "$SCRIPTS_DIR/install-node.sh"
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
            read -p "AI Tools（Claude Code）もインストールしますか？ [y/N]: " ai_choice
            print_info "全コンポーネントをインストール中..."
            all_args=()
            [[ "$ai_choice" =~ ^[Yy]$ ]] && all_args+=(--with-ai)
            if ! bash "$SCRIPTS_DIR/install-all.sh" "${all_args[@]}"; then
                print_error "一部のツールのインストールに失敗しました（上の一覧を確認してください）"
            fi
            ;;
        c|C)
            echo ""
            echo "インストールするものを選択してください（スペース区切り）："
            echo "  node rust cpp python"
            echo "  claude   （AI Tools・オプション）"
            echo "  fzf atuin zoxide starship lazygit gh zellij yazi"
            echo "  ml marimo duckdb typst"
            read -p "選択: " custom_choice

            for item in $custom_choice; do
                case $item in
                    node)     bash "$SCRIPTS_DIR/install-node.sh" ;;
                    rust)     bash "$SCRIPTS_DIR/install-c-cpp.sh"
                              bash "$SCRIPTS_DIR/install-rust.sh" ;;
                    cpp)      bash "$SCRIPTS_DIR/install-c-cpp.sh" ;;
                    python)   bash "$SCRIPTS_DIR/install-python.sh" ;;
                    claude)   bash "$SCRIPTS_DIR/install-node.sh"
                              bash "$SCRIPTS_DIR/install-claude-code.sh" ;;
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
    echo "バックアップ: $BACKUP_DIR"
    echo ""
    echo "次のステップ："
    echo "1. ログアウトして再ログイン（シェル変更を反映）"
    echo "2. または 'zsh' を実行して新しいシェルを開始"
    echo "3. 'source ~/.zshrc' で設定を再読み込み"
    echo ""
}

# スクリプト実行
main
