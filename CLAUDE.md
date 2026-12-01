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
├── zshrc                  # zsh設定（oh-my-zsh + Starship）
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
WORK_DIR=$(mktemp -d)
curl -Lo "${WORK_DIR}/tool.tar.gz" "https://github.com/.../releases/latest/download/..."
tar xf "${WORK_DIR}/tool.tar.gz" -C "${WORK_DIR}"
sudo install "${WORK_DIR}/tool" /usr/local/bin
rm -rf "${WORK_DIR}"
```

### Python製CLIツール

```bash
uv tool install <tool>
```

### 設定ファイルのリンク

```bash
mkdir -p "$HOME/.config/<tool>"
ln -sf "$HOME/dotfiles/<tool>/config" "$HOME/.config/<tool>/config"
```

## シェル環境

- **シェル**: zsh + Oh My Zsh
- **プロンプト**: Starship（`ZSH_THEME=""` で OMZ テーマを無効化し、oh-my-zsh source 後に初期化）
- **主なキーバインド**:
  - `Ctrl+R`: Atuin（履歴検索）
  - `Ctrl+F`: fzf（履歴検索・代替）
  - `Ctrl+T`: fzf（ファイル検索）
