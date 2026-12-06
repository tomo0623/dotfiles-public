# shellcheck shell=sh
# =============================================================================
# lib/detect-env.sh - いま動いている場所が「ホスト」か「コンテナ」かを判定する
#
# zshrc（zsh）と install.sh / scripts/*.sh（bash）の両方から source するので、
# どちらのシェルでも動く書き方（POSIX sh）だけを使う。
#
# 結果は DOTFILES_ENV に入る（"host" か "container"）。
# 先に DOTFILES_ENV を設定しておけば、判定を上書きできる:
#   DOTFILES_ENV=container bash install.sh     # ホスト上でコンテナ用の動作を試す
# =============================================================================

case "${DOTFILES_ENV:-}" in
    host | container) ;; # 明示的に指定されていれば、それを使う
    *)
        if [ -n "${REMOTE_CONTAINERS:-}" ] ||      # VS Code Dev Containers が設定する
            [ -n "${CODESPACES:-}" ] ||            # GitHub Codespaces
            [ -n "${DEVCONTAINER:-}" ] ||          # チームのイメージで設定してもよい目印
            [ -f /.dockerenv ] ||                  # Docker が全コンテナに作るファイル
            [ -f /run/.containerenv ]; then        # Podman が作るファイル
            DOTFILES_ENV=container
        else
            DOTFILES_ENV=host
        fi
        ;;
esac
export DOTFILES_ENV
