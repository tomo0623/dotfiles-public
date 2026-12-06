# ===============================================
# zshrc - 環境を判定して zsh/*.zsh を読み込むだけ
# ===============================================
# 設定の本体は役割ごとに分けてある:
#   zsh/host.zsh       ホスト専用（CUDA、pyenv、nvm、ccache、keychain など）
#   zsh/common.zsh     どこでも使う（oh-my-zsh、Starship、エイリアス、fzf、Atuin、zoxide）
#   zsh/container.zsh  コンテナ専用（ROS の読み込み、プロジェクトの仮想環境を PATH の先頭へ）
#   ~/.zshrc.local     このマシンだけの設定（Git 管理しない）

# ~/.zshrc はシンボリックリンク。リンク先をたどって dotfiles の場所を求める
# （クローン先が ~/dotfiles でなくても動く）。
export DOTFILES="${${(%):-%x}:A:h}"

# DOTFILES_ENV に "host" か "container" が入る
source "$DOTFILES/lib/detect-env.sh"

# 読み込む順番には理由がある:
#   host.zsh      は common.zsh より前（cargo などの PATH を通してから、エイリアスがツールの有無を調べる）
#   container.zsh は common.zsh より後（最後にプロジェクトの仮想環境を PATH の先頭に戻す）
[ "$DOTFILES_ENV" = host ] && source "$DOTFILES/zsh/host.zsh"
source "$DOTFILES/zsh/common.zsh"
[ "$DOTFILES_ENV" = container ] && source "$DOTFILES/zsh/container.zsh"

# マシン固有の設定（特定のホストだけで使う環境変数など）
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"

# 最後のコマンドが偽でも、シェルの起動を「失敗」にしない
true
