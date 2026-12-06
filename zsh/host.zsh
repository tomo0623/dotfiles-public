# ===============================================
# zsh/host.zsh - ホスト専用の設定
# ===============================================
# コンテナには持ち込まないもの。コンテナの中では、Python・CUDA・ビルド設定は
# チームのイメージ（Dockerfile と uv.lock）が決めるので、個人の設定で上書きしない。

# === SSH Agent (keychain) ===
# 複数のターミナルで SSH 鍵を共有し、パスフレーズの入力を初回だけにする。
# コンテナでは Dev Containers がホストの ssh-agent を転送するので不要。
if command -v keychain &> /dev/null && [ -f "$HOME/.ssh/id_ed25519" ]; then
    eval $(keychain --eval --quiet id_ed25519)
fi

# === Node.js (nvm) ===
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# === Rust (Cargo) ===
[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"

# === Python (pyenv) ===
if [ -d "$HOME/.pyenv" ]; then
    export PYENV_ROOT="$HOME/.pyenv"
    export PATH="$PYENV_ROOT/bin:$PATH"
    if command -v pyenv 1>/dev/null 2>&1; then
        eval "$(pyenv init -)"
    fi
fi

# === C/C++ Development ===
# ccache の有効化（ビルド高速化）
if command -v ccache &> /dev/null; then
    export PATH="/usr/lib/ccache:$PATH"
    export CCACHE_DIR="$HOME/.ccache"
fi

# CMake のビルド並列化と共通設定
export CMAKE_BUILD_PARALLEL_LEVEL=$(nproc)
export CMAKE_USER_MAKE_RULES_OVERRIDE="$DOTFILES/cmake/CMakeInit.cmake"

# === CUDA Environment ===
# ${VAR:+:$VAR} は「VAR が空でなければ ":" を付けて足す」という書き方。
# 単に $CUDA_HOME/lib64:$LD_LIBRARY_PATH と書くと、LD_LIBRARY_PATH が空のとき末尾が
# 空要素になり、カレントディレクトリがライブラリの検索対象に入ってしまう。
if [ -d /usr/local/cuda ]; then
    export CUDA_HOME=/usr/local/cuda
    export PATH="$CUDA_HOME/bin:$PATH"
    export LD_LIBRARY_PATH="$CUDA_HOME/lib64${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi

# === Python Environment ===
# 同じ理由で、PYTHONPATH も空要素（= カレントディレクトリ）を作らない書き方にする。
export PYTHONPATH="$HOME/projects${PYTHONPATH:+:$PYTHONPATH}"
