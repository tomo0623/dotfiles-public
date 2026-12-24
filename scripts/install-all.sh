#!/bin/bash
# すべてのツールを一括インストール
#
# 使い方:
#   bash install-all.sh              # AI Tools（Claude Code）と Rust を除く
#   bash install-all.sh --with-ai    # AI Tools も含める
#   bash install-all.sh --with-rust  # Rust も含める
#   bash install-all.sh --no-sudo  # sudo を使わない
#
# install.sh の「9) すべてインストール」から、基本セットアップ（リンク・Oh My Zsh・シェル変更）を
# 除いたものと同じ。途中のスクリプトが失敗しても残りを続け、最後に失敗したものを一覧表示する。
# 管理者権限の無いアカウントでは、入れられるものを入れ、管理者に頼むコマンドを最後に表示する。

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# </dev/null: 入力を求めない（AI Tools と Rust を入れるかどうかは --with-ai / --with-rust で決める）
exec bash "$DOTFILES_DIR/install.sh" --tools-only --select 9 "$@" </dev/null
