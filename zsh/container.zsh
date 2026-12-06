# ===============================================
# zsh/container.zsh - コンテナ専用の設定
# ===============================================
# common.zsh の後に読み込む。ここでやるのは 2 つだけ:
#   1. ROS 2 の環境を読み込む
#   2. プロジェクトの仮想環境を PATH の先頭に戻す
# CUDA・PYTHONPATH・CMake・pyenv などは設定しない（イメージ側が決める）。

# === ROS 2 ===
# チームのイメージは /etc/zsh/zshrc で読み込み済みのはずなので、まだのときだけ読む。
if [ -z "$AMENT_PREFIX_PATH" ]; then
    for _ros_setup in /opt/ros/${ROS_DISTRO:-jazzy}/setup.zsh /opt/ros/*/setup.zsh(N); do
        if [ -f "$_ros_setup" ]; then
            source "$_ros_setup"
            break
        fi
    done
    unset _ros_setup
fi

# === プロジェクトの仮想環境を最優先にする ===
# common.zsh が ~/.local/bin などを PATH の先頭に足すので、そのままだと個人で入れた
# ruff や pytest が、プロジェクトの仮想環境（uv.lock で固定したもの）より先に使われる。
# 最後に仮想環境の bin を先頭へ戻す。
_venv="${VIRTUAL_ENV:-${UV_PROJECT_ENVIRONMENT:-/opt/venv}}"
if [ -d "$_venv/bin" ]; then
    path=("$_venv/bin" ${path:#$_venv/bin})   # 重複を除いてから先頭に置く
    export PATH
fi
unset _venv
