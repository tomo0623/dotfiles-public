# ===============================================
# zsh/container.zsh - コンテナ専用の設定
# ===============================================
# common.zsh の後に読み込む。ここでやるのは 3 つだけ:
#   1. ROS 2 の環境を読み込む
#   2. ROS 2 / colcon の Tab 補完を登録し直す
#   3. プロジェクトの仮想環境を PATH の先頭に戻す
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

# === ROS 2 / colcon の Tab 補完 ===
# イメージ側（/etc/zsh/zshrc）が登録した補完は、common.zsh の oh-my-zsh が補完を初期化し直すときに消える。
# ここは oh-my-zsh の後なので、登録し直す。ファイルが無い環境（ROS の無いコンテナ）では何もしない。
# colcon を先に読む（colcon 側が補完を初期化し直すので、ros2 を後にする）。
for _comp in /usr/share/colcon_argcomplete/hook/colcon-argcomplete.zsh \
             /opt/ros/${ROS_DISTRO:-jazzy}/share/ros2cli/environment/ros2-argcomplete.zsh; do
    [ -f "$_comp" ] && source "$_comp"
done
unset _comp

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
