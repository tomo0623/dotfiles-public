#!/bin/bash
# Python開発環境セットアップスクリプト

set -e

echo "=== Python開発環境セットアップ ==="

# Python基本パッケージ
sudo apt install -y \
    python3-pip \
    python3-venv \
    python3-dev \
    python3-full \
    pipx \
    build-essential

# pipxのパス設定
pipx ensurepath

# pyenvのインストール（複数Pythonバージョン管理）
if [ ! -d "$HOME/.pyenv" ]; then
    echo "pyenvをインストール中..."
    curl https://pyenv.run | bash
    
    # pyenv必須の依存関係
    sudo apt install -y \
        make \
        libssl-dev \
        zlib1g-dev \
        libbz2-dev \
        libreadline-dev \
        libsqlite3-dev \
        wget \
        curl \
        llvm \
        libncursesw5-dev \
        xz-utils \
        tk-dev \
        libxml2-dev \
        libxmlsec1-dev \
        libffi-dev \
        liblzma-dev
else
    echo "pyenv は既にインストールされています"
fi

# poetryのインストール（パッケージ管理）
if ! command -v poetry &> /dev/null; then
    echo "poetryをインストール中..."
    curl -sSL https://install.python-poetry.org | python3 -
else
    echo "poetry は既にインストールされています"
fi

# uvのインストール（高速パッケージマネージャ・仮想環境管理）
if ! command -v uv &> /dev/null; then
    echo "uvをインストール中..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    source "$HOME/.local/bin/env"
else
    echo "uv は既にインストールされています"
fi

# よく使うツールのインストール（uv toolでグローバルインストール）
echo "Python開発ツールをインストール中..."
uv tool install ipython
uv tool install jupyterlab
uv tool install black
uv tool install ruff       # flake8より高速なリンター
uv tool install mypy
uv tool install pytest
uv tool install httpie

echo ""
echo "✅ Python開発環境のセットアップ完了"
echo ""
echo "📌 プロジェクトの開始方法："
echo "   1. プロジェクトディレクトリ作成: mkdir my-project && cd my-project"
echo "   2. 仮想環境作成:               uv venv"
echo "   3. 仮想環境有効化:             source .venv/bin/activate"
echo "   4. パッケージインストール:      uv pip install numpy pandas torch ..."
echo "   5. グローバルツール実行:        uv tool install <tool> / uvx <tool>"
echo ""
python3 --version 2>/dev/null || echo "python3: バージョン確認失敗"
uv --version 2>/dev/null || echo "uv: バージョン確認失敗"
