#!/bin/bash
# 機械学習ツールセットアップスクリプト

set -e

echo "=== 機械学習ツールセットアップ ==="

echo "⚠️  機械学習ライブラリは仮想環境での使用を推奨します"
echo ""
echo "このスクリプトはシステムツールのみをインストールします。"
echo "ML/DLライブラリは各プロジェクトの仮想環境にインストールしてください。"
echo ""

# システム監視ツール
echo "システム監視ツールをインストール中..."
sudo apt install -y \
    htop \
    nvtop \
    tmux \
    screen

# uvが必要（install-python.sh でインストール済みのはずだが念のため確認）
if ! command -v uv &> /dev/null; then
    echo "uvをインストール中..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    source "$HOME/.local/bin/env"
fi

# GPU監視ツール（uv toolでグローバルインストール）
if command -v nvidia-smi &> /dev/null; then
    echo "GPU監視ツールをインストール中..."
    uv tool install gpustat
fi

# Jupyter（グローバルで使えるように）
echo "JupyterLabをインストール中..."
uv tool install jupyterlab
uv tool install notebook

echo ""
echo "✅ 機械学習ツールのセットアップ完了"
echo ""
echo "📌 機械学習プロジェクトの開始方法："
echo ""
echo "  1. プロジェクトディレクトリ作成:"
echo "     mkdir ~/ml-project && cd ~/ml-project"
echo ""
echo "  2. 仮想環境作成:"
echo "     uv venv"
echo ""
echo "  3. 仮想環境有効化:"
echo "     source .venv/bin/activate"
echo ""
echo "  4. 基本ライブラリインストール:"
echo "     uv pip install numpy pandas matplotlib seaborn scikit-learn scipy"
echo ""
echo "  5. PyTorchインストール (CUDA 12.1):"
echo "     uv pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121"
echo ""
echo "  6. 便利ツール:"
echo "     uv pip install tensorboard wandb mlflow optuna tqdm ipywidgets"
echo ""
echo "  7. JupyterLabでプロジェクトを開く:"
echo "     jupyter lab"
echo ""
