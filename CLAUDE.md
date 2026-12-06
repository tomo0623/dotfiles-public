# Dotfiles - Claude Code ガイド

このリポジトリは Linux（Ubuntu/Kubuntu）の開発環境設定ファイル群です。

## Python 環境

**このプロジェクトでは Python 環境管理に `uv` を使用します。**

| 目的 | コマンド | ❌ 使わない |
|---|---|---|
| 仮想環境の作成 | `uv venv` | `python3 -m venv .venv` |
| パッケージインストール | `uv pip install <pkg>` | `pip install <pkg>` |
| グローバルCLIツール | `uv tool install <tool>` | `pipx install <tool>` |
| ツールの一時実行 | `uvx <tool>` | - |
| ツールのアップグレード | `uv tool upgrade <tool>` | `pipx upgrade <tool>` |

### 仮想環境の標準的な使い方

```bash
cd my-project
uv venv                        # .venv を作成
source .venv/bin/activate      # 有効化
uv pip install numpy pandas    # パッケージインストール
```

### グローバルツール（uv tool でインストール済み）

- `jupyter lab` / `jupyter notebook` - Jupyterノートブック
- `marimo` - リアクティブPythonノートブック
- `ipython` - 対話型シェル
- `black` / `ruff` - フォーマッタ・リンタ
- `mypy` - 型チェック

## リポジトリ構造

```
dotfiles/
├── CLAUDE.md              # このファイル
├── zshrc                  # 環境を判定して zsh/*.zsh を読み込むだけ
├── zsh/
│   ├── common.zsh         # どこでも使う設定（oh-my-zsh + Starship + fzf + Atuin + zoxide）
│   ├── host.zsh           # ホスト専用（CUDA、pyenv、nvm、ccache、keychain）
│   └── container.zsh      # コンテナ専用（ROS 2、仮想環境を PATH の先頭へ）
├── lib/
│   ├── detect-env.sh      # ホストかコンテナかを判定（DOTFILES_ENV）
│   └── common.sh          # スクリプト共通の変数と関数
├── .aliases               # エイリアス
├── .functions             # カスタム関数
├── starship/
│   └── starship.toml      # Starshipプロンプト設定
├── cargo/
│   └── config.toml        # Rust/Cargo設定
├── cmake/
│   └── CMakeInit.cmake    # CMake共通設定
└── scripts/
    ├── install-all.sh     # 全ツール一括インストール（AI Tools は --with-ai 指定時のみ）
    ├── install-python.sh  # Python環境（uv, pyenv, poetry）
    ├── install-ml-tools.sh # ML監視ツール・Jupyter
    └── install-*.sh       # 各ツールのインストールスクリプト
```

## インストールスクリプトの規約

新しいインストールスクリプトを作成するときのパターン：

### バイナリツール（GitHub Releases からダウンロード）

```bash
set -e
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/lib/common.sh"

WORK_DIR=$(mktemp -d)
curl -Lo "${WORK_DIR}/tool.tar.gz" "https://github.com/.../releases/latest/download/..."
tar xf "${WORK_DIR}/tool.tar.gz" -C "${WORK_DIR}"
install_bin "${WORK_DIR}/tool"      # sudo install ... /usr/local/bin と直接書かない
rm -rf "${WORK_DIR}"
```

### ホストとコンテナの両方で動かすための決まり

このリポジトリは、ホストでも Dev Container の中でも使う。スクリプトを足す・直すときは次を守る。

- 先頭で `lib/common.sh` を source する。`DOTFILES_DIR`・`IN_CONTAINER`・`INSTALL_DIR` と共通関数が使える
- バイナリは `install_bin` で置く（ホストは `/usr/local/bin`、コンテナは `~/.local/bin`。書き込めるなら sudo を使わない）
- apt は `apt_install` で呼ぶ（コンテナでは何もしない。必要なものはチームのイメージ側に入れる）
- dotfiles の場所は `$HOME/dotfiles` と決め打ちせず、`$DOTFILES_DIR`（zsh の中では `$DOTFILES`）を使う
- インストーラーに `~/.zshrc` を書き換えさせない（`~/.zshrc` はこのリポジトリへのリンクなので、差分が出る）。読み込みは `zsh/common.zsh` に書く
- コンテナで入力を求めない（`read` を使うなら、ホストでだけ・端末があるときだけ）
- zsh の設定は、どこでも使うものを `zsh/common.zsh`、ホストだけのものを `zsh/host.zsh`、コンテナだけのものを `zsh/container.zsh` に書く
- 変更したら `bash tests/test-install.sh` を実行する

### Python製CLIツール

```bash
uv tool install <tool>
```

### 設定ファイルのリンク

```bash
link_config "<tool>/config" "$HOME/.config/<tool>/config"
```

## シェル環境

- **シェル**: zsh + Oh My Zsh
- **プロンプト**: Starship（`ZSH_THEME=""` で OMZ テーマを無効化し、oh-my-zsh source 後に初期化）
- **主なキーバインド**:
  - `Ctrl+R`: Atuin（履歴検索）
  - `Ctrl+F`: fzf（履歴検索・代替）
  - `Ctrl+T`: fzf（ファイル検索）
