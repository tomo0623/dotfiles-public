# ===============================================
# Zsh Configuration for ML Development
# ===============================================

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

source $ZSH/oh-my-zsh.sh

# ===============================================
# Starship (oh-my-zsh の後に初期化すること)
# ===============================================
# oh-my-zshのプラグインを活かしつつ、プロンプトのみStarshipに置き換える
if command -v starship &> /dev/null; then
    eval "$(starship init zsh)"
fi

# ===============================================
# SSH Agent (keychain)
# ===============================================

# keychainで複数ターミナル間でSSH鍵を共有
# 再起動後もパスフレーズを記憶（初回のみ入力）
if command -v keychain &> /dev/null && [ -f "$HOME/.ssh/id_ed25519" ]; then
    # 使用するSSH鍵を指定（複数可）
    eval $(keychain --eval --quiet id_ed25519)
fi

# ===============================================
# Path Settings
# ===============================================

# === Node.js (nvm) ===
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# === Rust (Cargo) ===
[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"

# === Python (pyenv) ===
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
if command -v pyenv 1>/dev/null 2>&1; then
  eval "$(pyenv init -)"
fi

# === Poetry & Local binaries ===
export PATH="$HOME/.local/bin:$PATH"

# === Zoxide ===
export PATH="$HOME/.local/bin:$PATH"

# === C/C++ Development ===
# ccacheの有効化（ビルド高速化）
if command -v ccache &> /dev/null; then
    export PATH="/usr/lib/ccache:$PATH"
    export CCACHE_DIR="$HOME/.ccache"
fi

# CMakeのビルド並列化
export CMAKE_BUILD_PARALLEL_LEVEL=$(nproc)
export CMAKE_USER_MAKE_RULES_OVERRIDE="$HOME/dotfiles/cmake/CMakeInit.cmake"

# === CUDA Environment ===
export CUDA_HOME=/usr/local/cuda
export PATH=$CUDA_HOME/bin:$PATH
export LD_LIBRARY_PATH=$CUDA_HOME/lib64:$LD_LIBRARY_PATH

# === Python Environment ===
export PYTHONPATH=$HOME/projects:$PYTHONPATH

# ===============================================
# Aliases (Load from separate file)
# ===============================================
[ -f "$HOME/dotfiles/.aliases" ] && source "$HOME/dotfiles/.aliases"

# ===============================================
# Functions (Load from separate file)
# ===============================================
[ -f "$HOME/dotfiles/.functions" ] && source "$HOME/dotfiles/.functions"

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
# Host-specific Settings
# ===============================================

# ホスト名による設定分岐
# 例: ホスト名ごとに設定を追加したい場合は以下を編集
case $(hostname) in
    my-desktop)
        # このホスト固有の設定
        ;;
    vast-*|lambda-*)
        # クラウドGPU環境での設定
        ;;
esac

# ===============================================
# Welcome Message
# ===============================================

# システム情報を表示（初回ログイン時のみ）
if [ -z "$TMUX" ] && [ -z "$ZSHRC_LOADED" ]; then
    export ZSHRC_LOADED=1
    echo "🚀 Welcome to Personal Development Environment"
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
if [ -f "$HOME/.atuin/bin/env" ]; then
    . "$HOME/.atuin/bin/env"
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
