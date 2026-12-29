# ===============================================
# zsh/common.zsh - ホストでもコンテナでも使う設定
# ===============================================

# === Local binaries ===
# Starship・zoxide・lazygit などを ~/.local/bin に入れることがあるので、最初に通しておく
# （下の「Starship があるか」の判定より前に必要）。
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac

# === Locale ===
# SSH やエディタの接続では、接続元の LANG（en_US.UTF-8 など）が持ち込まれる。そのロケールが、この機械に
# 作られていないと、zsh は英数字しか扱えなくなり、ターミナルで日本語が打てない（エラーは出ない）。
# いまの LANG が、この機械に無い（または、空の）ときだけ、あるものに替える: 日本語のロケールがあればそれ、
# 無ければ C.UTF-8（コンテナは、ふつう C.UTF-8 だけ）。この機械にあるロケールを自分で選んでいる人の設定は、変えない。
_lang_want="${LANG//UTF-8/utf8}"   # locale -a は、UTF-8 を utf8 と書く
if [ -z "$LANG" ] || ! locale -a 2>/dev/null | grep -qixF -- "$_lang_want"; then
    if locale -a 2>/dev/null | grep -qix "ja_JP.utf8"; then
        export LANG=ja_JP.UTF-8
    else
        export LANG=C.UTF-8
    fi
fi
unset _lang_want

# === Oh My Zsh Settings ===
export ZSH="$HOME/.oh-my-zsh"

# テーマ設定
# Starshipがインストールされている場合はOMZテーマを無効化（Starshipがプロンプトを管理）
if command -v starship &> /dev/null; then
    ZSH_THEME=""
else
    ZSH_THEME="robbyrussell"
fi

# プラグイン設定
plugins=(
    git
    docker
    python
    pip
    virtualenv
    zsh-autosuggestions
    zsh-syntax-highlighting
)

# Oh My Zsh が無い環境（インストール前など）でもエラーにしない
[ -f "$ZSH/oh-my-zsh.sh" ] && source "$ZSH/oh-my-zsh.sh"

# ===============================================
# Starship (oh-my-zsh の後に初期化すること)
# ===============================================
# oh-my-zshのプラグインを活かしつつ、プロンプトのみStarshipに置き換える
if command -v starship &> /dev/null; then
    eval "$(starship init zsh)"
fi

# ===============================================
# Aliases / Functions (Load from separate file)
# ===============================================
[ -f "$DOTFILES/.aliases" ] && source "$DOTFILES/.aliases"
[ -f "$DOTFILES/.functions" ] && source "$DOTFILES/.functions"

# ===============================================
# Additional Settings
# ===============================================

# 履歴設定
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
setopt SHARE_HISTORY

# ディレクトリ移動の改善
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS

# 補完の改善
setopt COMPLETE_IN_WORD
setopt ALWAYS_TO_END

# エラー修正
setopt CORRECT

# カラー設定
export CLICOLOR=1
export LSCOLORS=GxFxCxDxBxegedabagaced

# エディタ設定
export EDITOR='vim'
export VISUAL='vim'

# ===============================================
# Welcome Message
# ===============================================

# システム情報を表示（初回ログイン時のみ）
if [ -z "$TMUX" ] && [ -z "$ZSHRC_LOADED" ]; then
    export ZSHRC_LOADED=1
    if [ "$DOTFILES_ENV" = container ]; then
        echo "📦 Dev Container${ROS_DISTRO:+ (ROS 2 $ROS_DISTRO)}"
    else
        echo "🚀 Welcome to Personal Development Environment"
    fi
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    # GPUの有無を確認
    if command -v nvidia-smi &> /dev/null; then
        echo "🎮 GPU: Available"
        nvidia-smi --query-gpu=name --format=csv,noheader | head -n1
    fi

    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
fi

# ===============================================
# fzf (Fuzzy finder)
# ===============================================
# fzfを先に読み込む（Atuinがキーバインドを上書きする）
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# fzfのCtrl+Rを無効化してCtrl+Fに変更（Atuinと競合しないように）
if command -v fzf &> /dev/null; then
    # Ctrl+Rの上書きを解除（Atuinが使用）
    bindkey -r '^R'
    # Ctrl+Fでfzf履歴検索を使用
    bindkey '^F' fzf-history-widget
fi

# ===============================================
# Shell History Management (Atuin)
# ===============================================
# Atuin: Ctrl+Rで高機能な履歴検索を使用
# Atuin は ~/.atuin/bin に入る。インストーラーに PATH を書き換えさせていないので、ここで通す。
if [ -d "$HOME/.atuin/bin" ]; then
    case ":$PATH:" in
        *":$HOME/.atuin/bin:"*) ;;
        *) export PATH="$HOME/.atuin/bin:$PATH" ;;
    esac
fi
if command -v atuin &> /dev/null; then
    eval "$(atuin init zsh)"
fi

# ===============================================
# Zoxide (Smart cd command)
# ===============================================
if command -v zoxide &> /dev/null; then
    eval "$(zoxide init zsh)"
fi

# ===============================================
# lazygit
# ===============================================
if command -v lazygit &> /dev/null; then
    alias lg='lazygit'
fi

# ===============================================
# Yazi (Terminal file manager)
# ===============================================
# yazi終了時にカレントディレクトリを変更するラッパー関数
if command -v yazi &> /dev/null; then
    function y() {
        local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
        yazi "$@" --cwd-file="$tmp"
        if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
            builtin cd -- "$cwd"
        fi
        rm -f -- "$tmp"
    }
fi
