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
├── setup.sh               # ブートストラップ（clone → install.sh）
├── setup-admin.sh         # 管理者が実行する。全員で共有するもの（apt パッケージと /usr/local/bin のツール）を入れる
├── install.sh             # ユーザーが実行する。個人の設定と、アカウントごとに持つ道具を入れる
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
    ├── install-all.sh     # 全ツール一括インストール（AI Tools は --with-ai、Rust は --with-rust 指定時のみ）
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
curl -fLo "${WORK_DIR}/tool.tar.gz" "https://github.com/.../releases/latest/download/..."
tar xf "${WORK_DIR}/tool.tar.gz" -C "${WORK_DIR}"
install_bin "${WORK_DIR}/tool"      # sudo install ... /usr/local/bin と直接書かない
rm -rf "${WORK_DIR}"
```

全員で共有するツール（`/usr/local/bin` に置くもの）は、次の 2 行も入れる。

```bash
require_install_dir "ツール名"      # ダウンロードの前。置けないアカウントなら「管理者の対応待ち」で終わる
bin_only && exit 0                  # バイナリを置いた直後。この先に、設定のリンクなど個人の処理を書く
```

### 共有するものと、個人のもの

複数人で使う PC を前提に、2 つの層に分けている。**全員で共有できるものを、各アカウントのホームに重複して置かない。**

| 層 | 中身 | 入れる人 |
|---|---|---|
| 共有 | apt パッケージ、`/usr/local/bin` のツール（`setup-admin.sh` の `tools` グループ） | 管理者（`setup-admin.sh`） |
| 個人 | 設定のリンク、履歴、アカウントごとに版を切り替える道具（uv・nvm・rustup） | 各ユーザー（`install.sh`。sudo を使わない） |

- 新しいツールを足すときは、まず共有にできないかを考える（apt にあれば apt、単体のバイナリなら `tools` グループ）
- `scripts/*.sh` と `install.sh` に `sudo` や `apt` を直接書かない
- apt パッケージが要るときは、`setup-admin.sh` の `group_packages` に名前を足し、スクリプトでは `ensure_system_groups <グループ>` を呼ぶ（管理者なら入れる。そうでなければ管理者への依頼文を出して 1 を返す）
- `/usr/local/bin` に置くツールを足すときは、`setup-admin.sh` の `SHARED_TOOLS` に名前を足し、`scripts/install-<名前>.sh` を上の型で書く（`setup-admin.sh` が `DOTFILES_BIN_ONLY=1` を付けて、このスクリプトを呼ぶ）
- 共有のものが無いと進められないときは `exit "$EXIT_PENDING"`（20）で終わる。`install.sh` は、これを失敗ではなく「管理者の対応待ち」として報告する。無くても動くなら、知らせるだけで先へ進む
- `install.sh` にコンポーネントを足すときは、`ALL_COMPONENTS`・`components_for_choice`・`groups_for` を合わせる
- 使う人が限られる重いもの（AI Tools、Rust）は「すべて」に含めず、y/N で確認する（`--with-ai`・`--with-rust`）
- GitHub の最新バージョンは `github_latest_tag owner/repo` で調べる（API の回数制限に当たらない）。ダウンロードの `curl` には `-f` を付ける（404 のページを保存して先へ進まないように）
- uv は `ensure_uv` で入れる

### ホストとコンテナの両方で動かすための決まり

このリポジトリは、ホストでも Dev Container の中でも使う。スクリプトを足す・直すときは次を守る。

- 先頭で `lib/common.sh` を source する。`DOTFILES_DIR`・`IN_CONTAINER`・`INSTALL_DIR` と共通関数が使える
- バイナリは `install_bin` で置く（ホストは `/usr/local/bin`、コンテナは `~/.local/bin`。書き込めるなら sudo を使わない）
- コンテナでは apt を使わない（`ensure_system_groups` はコンテナでは何もしない。必要なものはチームのイメージ側に入れる）
- dotfiles の場所は `$HOME/dotfiles` と決め打ちせず、`$DOTFILES_DIR`（zsh の中では `$DOTFILES`）を使う
- インストーラーに `~/.zshrc` を書き換えさせない（`~/.zshrc` はこのリポジトリへのリンクなので、差分が出る）。読み込みは `zsh/common.zsh` に書く。書き換えを止める指定の例: rustup は `--no-modify-path`、nvm は `PROFILE=/dev/null`、uv は `UV_NO_MODIFY_PATH=1`
- コンテナで入力を求めない（`read` を使うなら、ホストでだけ・端末があるときだけ）
- zsh の設定は、どこでも使うものを `zsh/common.zsh`、ホストだけのものを `zsh/host.zsh`、コンテナだけのものを `zsh/container.zsh` に書く
- 変更したら `bash tests/test-install.sh`（コンテナ用）と `bash tests/test-host.sh user`（管理者権限の無いアカウント）を実行する。apt や Rust に関わる変更なら `bash tests/test-host.sh admin` も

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
