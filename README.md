# Dotfiles - Linux開発環境セットアップ

Linux（Ubuntu）の開発環境をまとめて構築するための dotfiles です。

> 個人の環境設定を参考として公開しているものです。動作保証・サポート・Issue / Pull Request への対応は行いません。
> 利用する場合は自己責任で、必要に応じて fork して自分の環境に合わせて調整してください。

## 🎯 特徴

- **ワンコマンドブートストラップ**: clone・環境構築まで自動化（SSH鍵不要、HTTPSでclone）
- **モジュール式**: 必要なツールだけを選択インストール可能
- **機械学習特化**: CUDA、PyTorch、各種MLツールに最適化
- **複数環境対応**: Ubuntu/Kubuntu、クラウドGPU環境でも同じ設定を再現
- **管理者と一般アカウントで役割を分ける**: 全員で共有するもの（apt パッケージと `/usr/local/bin` のツール）は管理者が 1 回入れ、各ユーザーは sudo なしで個人の設定を入れる（[詳細](#-管理者権限sudoの無いアカウントで使う)）
- **ホストとコンテナの両対応**: 同じリポジトリを、ホストでも Dev Container の中でも使える（[詳細](#-コンテナdev-containerで使う)）

## 📦 含まれるツール

- **Shell**: zsh + Oh My Zsh + 便利なプラグイン
- **Prompt**: Starship（oh-my-zshと連携）
- **Shell Tools**: Atuin（履歴管理）、fzf（ファジー検索）、Zoxide（スマートcd）
- **Terminal Tools**: Zellij（ターミナルマルチプレクサ）、Yazi（ファイルマネージャ）
- **Git Tools**: lazygit（TUI Gitクライアント）、GitHub CLI (gh)
- **AI Tools（オプション）**: Claude Code（AI支援コーディング）
- **Node.js**: nvm + npm/yarn/pnpm
- **CLI Tools**: ripgrep, fd, bat, eza（apt。`ls`・`cat`・`grep` を置き換える）
- **Rust（オプション）**: rustup + Cargo + cargo-edit / cargo-watch（Rust で開発する人向け）
- **C/C++**: gcc, g++, clang, cmake, gdb, valgrind等
- **Python**: uv（メイン）+ pyenv + poetry + 機械学習ライブラリ
- **ML Tools**: PyTorch, TensorFlow, JupyterLab等
- **Data Tools**: marimo（リアクティブノートブック）、DuckDB（インプロセス分析DB）
- **Document**: Typst（モダン組版システム）

## 🚀 クイックスタート

### 1. 初回セットアップ（ワンコマンドブートストラップ）

dotfilesのclone（HTTPS）から環境構築まで自動で行います：

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/tomo0623/dotfiles-public/main/setup.sh)
```

> **注意**: `curl ... | bash` ではなく `bash <(curl ...)` を使用してください。
> `| bash` だとパイプがstdinを占有し、`install.sh` のメニュー選択が動作しません。

クローン元を変えたい場合は環境変数 `DOTFILES_REPO` で指定できます：

```bash
DOTFILES_REPO=https://github.com/tomo0623/dotfiles-public.git bash setup.sh
```

**setup.sh が行うこと:**

1. `git` と `curl` があるかを確認（無ければ、管理者のアカウントでは apt で入れる。一般のアカウントでは、管理者に頼むコマンドを表示して終わる）
2. dotfiles を `~/dotfiles` へ HTTPS で clone
3. `install.sh` を起動（↓）。`setup.sh` に付けた引数は、そのまま `install.sh` に渡る

管理者権限（sudo）の無いアカウントでも、同じコマンドで実行できます。そのときの動作は[こちら](#-管理者権限sudoの無いアカウントで使う)。

### 2. dotfiles clone 済みの場合

すでに `~/dotfiles` がある環境では `install.sh` を直接実行できます：

```bash
cd ~/dotfiles
bash install.sh
```

### 3. セットアップオプション

`install.sh` を実行すると以下のメニューが表示されます：

```
1) 基本設定のみ（zsh, vim, git）
2) + Node.js & npm
3) + Rust（Rust で開発する人向け）  # ※ C/C++環境を自動でインストール
4) + C/C++ 開発環境
5) + Python開発環境（uv）
6) + AI Tools（Claude Code）※オプション
7) + Shell Tools（rg/fd/bat/eza, Atuin, Zoxide, fzf, Starship, lazygit, gh, Zellij, Yazi）
8) + 機械学習・データツール（JupyterLab, marimo, DuckDB, Typst）
9) すべてインストール（推奨）  # AI Tools と Rust は y/N で確認
c) カスタム選択
```

AI Tools と Rust はオプションです。「9) すべてインストール」でも、確認で `y` を選んだ場合のみインストールされます。

- **AI Tools（Claude Code）**: 使う人だけが入れる
- **Rust**: Rust で開発する人だけが入れる（ホームに約 1.5GB）。`rg`・`fd`・`bat`・`eza` は apt で入るので、これらのために Rust を入れる必要はありません

`install-all.sh` を直接実行する場合や、メニューを出さずに実行する場合は、オプションで指定します：

```bash
bash ~/dotfiles/scripts/install-all.sh                         # AI Tools と Rust なし
bash ~/dotfiles/scripts/install-all.sh --with-ai               # AI Tools あり
bash ~/dotfiles/scripts/install-all.sh --with-ai --with-rust   # 両方あり
```

**注意事項**:

- 1〜9 いずれを選んでも基本セットアップ（Oh My Zsh・シンボリックリンク・デフォルトシェル変更）は必ず実行されます
- どれかのツールのインストールに失敗しても、残りを続けて、最後に失敗したものをまとめて表示します
- 全員で共有するもの（apt パッケージと、`/usr/local/bin` に置く Starship・lazygit・Zellij・Yazi・DuckDB・Typst）は、管理者のアカウントで実行したときだけ入ります。一般のアカウントでは「管理者の対応待ち」として、頼むコマンドを表示します（[詳細](#-管理者権限sudoの無いアカウントで使う)）
- **Rustのインストールには C/C++ コンパイラが必要です**（選択肢3は自動で先にインストール）
- **Python環境は `uv` で管理**：グローバルツールは `uv tool install`、仮想環境は `uv venv`
- 再実行しても安全です（既存ファイルは自動でバックアップされます）

メニューを出さずに実行することもできます（スクリプトから呼ぶとき用）：

```bash
bash install.sh --select 7                  # メニューの番号を指定
bash install.sh --select "fzf starship"     # カスタム選択の名前を指定
bash install.sh --select 9 --with-ai        # すべて + AI Tools（確認なし）
bash install.sh --select 9 --with-rust      # すべて + Rust（確認なし）
bash install.sh --tools-only --select "gh"  # 基本セットアップを飛ばして、ツールだけ入れ直す
bash install.sh --no-sudo                   # 管理者のアカウントでも sudo を使わない
```

### 4. 個別スクリプトの実行

```bash
# 特定のツールのみインストール
cd ~/dotfiles/scripts

./install-node.sh          # Node.js環境
./install-rust.sh          # Rust環境（Rust で開発する人向け）
./install-cli.sh           # rg・fd・bat・eza（apt）
./install-c-cpp.sh         # C/C++環境
./install-python.sh        # Python環境
./install-ml-tools.sh      # ML関連ツール
./install-starship.sh      # Starshipプロンプト
./install-lazygit.sh       # lazygit（TUI Gitクライアント）
./install-gh.sh            # GitHub CLI
./install-zellij.sh        # Zellijターミナルマルチプレクサ
./install-yazi.sh          # Yaziファイルマネージャ
./install-marimo.sh        # marimoノートブック
./install-typst.sh         # Typst組版システム
./install-duckdb.sh        # DuckDB分析DB
./install-all.sh           # すべてまとめて
```

共有のもの（apt パッケージや `/usr/local/bin` のツール）が要るスクリプトは、管理者のアカウントなら不足分を入れ、そうでなければ「管理者に頼むコマンド」を表示します。

## 🔑 管理者権限（sudo）の無いアカウントで使う

この dotfiles が入れるものは、2 つの層に分かれています。**全員で共有できるものは管理者が 1 回だけ入れ、各アカウントのホームには、個人のものだけを置きます。**

| 層 | 入れるもの | 誰が実行するか | スクリプト |
|---|---|---|---|
| 共有 | apt パッケージ（zsh、gcc、cmake、ripgrep、gh など）と、`/usr/local/bin` に置くツール（Starship・lazygit・Zellij・Yazi・DuckDB・Typst） | 管理者が、PC 1 台につき 1 回 | `setup-admin.sh` |
| 個人 | zsh の設定とリンク、Oh My Zsh、fzf・zoxide・Atuin（履歴）、uv と uv tool、Node.js（nvm）、Rust（rustup）、Claude Code | 各ユーザーが、自分のアカウントで | `setup.sh` / `install.sh` |

個人の層に置いているのは、設定・履歴と、アカウントごとに版を切り替えて使う道具（uv・nvm・rustup）です。これらは、もともと各自のホームに入る作りになっています。

**使う人は、アカウントの種類を気にせず、同じコマンドを実行するだけです。**

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/tomo0623/dotfiles-public/main/setup.sh)
```

- **管理者のアカウント**（`sudo` グループに入っている）: 不足している共有のものも、続けて入れます（sudo のパスワードを聞かれます）
- **一般のアカウント**: sudo を一度も使いません。個人の層を入れ、最後に「不足している共有のもの」と「管理者に頼むコマンド」を表示します

最後に出る表示の例：

```
ℹ️  管理者の対応を待っているもの: cpp starship lazygit gh
=== 全ユーザーで共有するものの確認（管理者が入れるもの）===
  ✅ base    すべて入っています
  ❌ cpp     不足: build-essential cmake clang ...
             → C/C++ 開発環境と Rust（cargo のビルドに gcc が要る）が使えません
  ❌ cli     不足: ripgrep fd-find bat eza gh
             → rg・fd・bat・eza（ls / cat / grep の置き換え）と GitHub CLI が使えません
  ❌ tools   不足: starship lazygit zellij yazi duckdb typst
             → Starship（プロンプト）・lazygit・Zellij・Yazi・DuckDB・Typst が使えません

これらを入れるには管理者権限（sudo）が必要です。
管理者（sudo が使えるアカウント）に、次のコマンドを実行してもらってください。
（dotfiles のクローンは不要。apt パッケージと、/usr/local/bin に置くツールが入ります）

     bash <(curl -fsSL https://raw.githubusercontent.com/tomo0623/dotfiles-public/main/setup-admin.sh) --groups "cpp cli tools"
```

不足が apt パッケージだけのときは、`sudo apt-get install -y ...` の 1 行も合わせて表示します。

管理者に入れてもらったあと、自分のアカウントでもう一度 `bash ~/dotfiles/install.sh` を実行すると、待っていたものの設定（Starship の設定ファイルのリンクなど）が入ります。

おすすめの順番は、**先に管理者が `setup-admin.sh` を実行し、そのあと各ユーザーが `setup.sh` を実行する**ことです。こうすると、各ユーザーの実行は 1 回で終わります。

### 管理者が実行するもの（setup-admin.sh）

`setup-admin.sh` は、このファイル単体で動きます（dotfiles のクローンは不要）。共有のものを入れるだけで、管理者のホームの設定には触りません。

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/tomo0623/dotfiles-public/main/setup-admin.sh)
```

クローン済みなら、次のように使えます。

```bash
bash ~/dotfiles/setup-admin.sh                      # 不足しているものをすべて入れる
bash ~/dotfiles/setup-admin.sh --groups "base cpp"  # グループを選んで入れる
bash ~/dotfiles/setup-admin.sh --chsh alice         # ユーザー alice のログインシェルを zsh に変える
bash ~/dotfiles/setup-admin.sh --check              # 調べるだけ（sudo 不要。一般のアカウントでも実行できる）
```

| グループ | 中身 | 無いとどうなるか |
|---|---|---|
| `base` | zsh・git・curl・wget・unzip・xz-utils・file・libatomic1 | zsh・git・curl は必須。残りは Yazi・Typst・Node.js が使う |
| `cli` | ripgrep・fd-find・bat・eza・tokei・gh | `ls`・`cat`・`grep` の置き換えと GitHub CLI が使えない |
| `tools` | Starship・lazygit・Zellij・Yazi・DuckDB・Typst（apt ではなく、最新のリリースを `/usr/local/bin` に置く） | これらのコマンドが使えない |
| `cpp` | gcc・clang・cmake・gdb・valgrind・各種 `-dev` ライブラリ・ccache | C/C++ 開発環境と Rust が使えない |
| `python` | python3-dev・python3-venv と、pyenv で Python をビルドするためのライブラリ | pyenv でのビルドができない（uv だけなら不要） |
| `ml` | htop・nvtop・tmux・screen | これらのコマンドが無いだけ |
| `extras` | ffmpegthumbnailer・unar・jq・poppler-utils・imagemagick | Yazi のプレビューの一部が出ない |

- apt パッケージの名前は `setup-admin.sh` の `group_packages` にだけ書いてあります。その OS の apt に無いパッケージ（Ubuntu 22.04 の eza など）は、止まらずに飛ばします
- gh は GitHub 公式の apt リポジトリを登録して入れるので、`apt upgrade` で更新されます
- `tools` のツールを更新するときは、`/usr/local/bin` の該当ファイルを消してから、もう一度 `setup-admin.sh` を実行します
- `rg`・`fd`・`bat` などを cargo などで入れ済みのアカウントでは、同じコマンドがあるので「不足」として扱いません

管理者に頼めない事情があって、`tools` のツールを自分のホームに入れたいときは、置き場所を指定して実行します（アカウントごとに約 210MB 使います）。

```bash
INSTALL_DIR=~/.local/bin bash ~/dotfiles/install.sh --tools-only --select "starship lazygit zellij yazi duckdb typst"
```

### 管理者かどうかの判定

`sudo`・`admin`・`wheel` のどれかのグループに入っていれば、管理者として扱います。権限の無いアカウントで `sudo` を試すと管理者に記録が残るので、試さずにグループだけで判定しています。判定を変えたいときは、`--sudo`（sudo を使う）か `--no-sudo`（使わない）を付けます。

### ログインシェル（zsh）

`chsh` は自分のパスワードで実行できるので、ふつうは一般のアカウントでも zsh に切り替わります。LDAP などで管理されたアカウントで失敗したときは、止まらずに、次の 2 つの方法を表示します。

- 管理者に `sudo chsh -s /usr/bin/zsh ユーザー名` を実行してもらう（`setup-admin.sh --chsh ユーザー名` でも同じ）
- 自分の `~/.bashrc` の最後に `[ -t 1 ] && command -v zsh >/dev/null && exec zsh` を足す

## 📦 コンテナ（Dev Container）で使う

同じリポジトリを、ホストと Dev Container の両方で使えます。`install.sh` と `zshrc` が、いま動いている場所を自分で判定して動作を切り替えます。

### 設定方法

VS Code の**ユーザー設定**（`settings.json`）に書きます。チームのリポジトリの `devcontainer.json` には書きません（個人の設定なので）。

```jsonc
{
  "dotfiles.repository": "tomo0623/dotfiles-public",
  "dotfiles.targetPath": "~/dotfiles",
  "dotfiles.installCommand": "install.sh",
  "terminal.integrated.defaultProfile.linux": "zsh"
}
```

これで、Dev Container を作るたびに、この dotfiles が自動でクローンされ、`install.sh` が実行されます。

### ホストとコンテナでの動作の違い

| | ホスト | コンテナ |
|---|---|---|
| 判定方法 | 下のどれにも当てはまらない | `REMOTE_CONTAINERS`・`CODESPACES`・`DEVCONTAINER` のどれかが設定されている、または `/.dockerenv`・`/run/.containerenv` がある |
| メニュー | 表示して選ぶ | 表示しない（入力を求めない） |
| `sudo`・`apt` | 管理者のアカウントでだけ、共有のものを入れるために使う | 使わない |
| `chsh` | 使う（自分のパスワード） | 使わない |
| バイナリの置き場所 | `/usr/local/bin`（全員で共有） | `~/.local/bin` |
| `~/.gitconfig` | 自分のファイルにして、dotfiles の `gitconfig` を読み込む 1 行を足す（リンクにしない。名前とメールアドレスは、ここに入れる） | 触らない（Dev Containers がホストからコピーした設定と認証を残す） |
| 入るツール | メニューで選んだもの | fzf・Starship・zoxide・Atuin・lazygit・Zellij・Yazi |
| Claude Code | 本体と個人設定 | 個人設定のリンクだけ（本体はチームの `devcontainer.json` の Feature が入れる） |
| 読み込む zsh 設定 | `zsh/host.zsh` → `zsh/common.zsh` | `zsh/common.zsh` → `zsh/container.zsh` |
| 失敗したとき | 残りを続け、最後に一覧を表示する（失敗があれば終了コード 1） | 残りを続け、終了コード 0 で終わる（dotfiles のせいでコンテナの作成を失敗させない） |

コンテナでは、次のものを**設定しません**。Python・CUDA・ビルドの設定は、チームのイメージ（Dockerfile と `uv.lock`）が決めるためです。

- `CUDA_HOME`・`LD_LIBRARY_PATH`・`PYTHONPATH`
- `CMAKE_USER_MAKE_RULES_OVERRIDE`・ccache
- pyenv・nvm・cargo・keychain

代わりに、ROS 2（`/opt/ros/<distro>/setup.zsh`）を読み込み、プロジェクトの仮想環境（`$VIRTUAL_ENV`、`$UV_PROJECT_ENVIRONMENT`、どちらも無ければ `/opt/venv`）を PATH の先頭に置きます。

### イメージ側に入れておくもの

dotfiles はコンテナで apt を使いません。次のものは、チームの Dockerfile で入れておきます。

- 必須: `zsh`・`git`・`curl`・`ca-certificates`
- あるとよい: `unzip`（無ければ `python3` で展開）、`file`（Yazi のプレビュー）、`ripgrep`・`fd-find`・`bat`

### 調整

| やりたいこと | 方法 |
|---|---|
| コンテナで入れるツールを変える | `install.sh` の `CONTAINER_TOOLS` の既定値を変える。または、`install.sh` が実行される時点のコンテナ内に環境変数 `DOTFILES_CONTAINER_TOOLS="fzf starship"` を設定しておく |
| 判定を上書きする | `DOTFILES_ENV=container` または `DOTFILES_ENV=host`（`install.sh --container` / `--host` でも同じ） |
| バイナリの置き場所を変える | `INSTALL_DIR=/path/to/bin` |
| このマシンだけの設定を足す | `~/.zshrc.local`（Git 管理しない。ホストでもコンテナでも最後に読み込まれる） |

### 動作確認

```bash
bash tests/test-install.sh            # Docker なしで確認（空のホームと偽の sudo を使う）
bash tests/test-install.sh --docker   # 本物のコンテナ（ubuntu:24.04、一般ユーザー、sudo なし）で確認
```

実際のホームディレクトリには触りません。ツール本体をダウンロードするので 1〜2 分かかります。

ホスト用のセットアップ（管理者／一般のアカウント）は、次で確認できます。こちらも Docker の中で動かします。

```bash
bash tests/test-host.sh user      # 管理者権限の無いアカウント（sudo を一度も呼ばないことを確認）
bash tests/test-host.sh admin     # 管理者のアカウント（10〜20 分。Rust のツールをビルドするため）
bash tests/test-host.sh request   # 管理者が setup-admin.sh を実行したあとの、一般のアカウント
IMAGE=ubuntu:26.04 SELECT="gh duckdb" bash tests/test-host.sh user   # OS と選択を変える
```

### 履歴を残したいとき

Atuin と zoxide の履歴は `~/.local/share` に入るので、コンテナを作り直すと消えます。残したい場合は、`devcontainer.json` でここを名前付きボリュームにします。

## ⚙️ 個人設定のカスタマイズ

### Git設定

名前とメールアドレスは、dotfiles には入れません（公開のリポジトリなので）。自分の `~/.gitconfig` に入れます。

```bash
git config --global user.name "自分の名前"
```

```bash
git config --global user.email "自分のメールアドレス"
```

`~/.gitconfig` は、dotfiles へのリンクではなく、Git で管理しない自分のファイルです。`install.sh` が、dotfiles の `gitconfig`（エイリアスなど、全員で同じにする設定）を読み込む 1 行を足します。

```ini
[include]
    path = ~/dotfiles/gitconfig
```

- `git lfs install` などの道具が `~/.gitconfig` に書き足しても、dotfiles に差分は出ません。
- Dev Containers は、ホストの `~/.gitconfig` をコンテナへコピーします。名前とメールアドレスが、このファイルに直接書いてあるので、コンテナの中のコミットにも効きます。

### VS Code設定のエクスポート

#### 現在の設定をエクスポート

```bash
# settings.jsonのエクスポート
cp ~/.config/Code/User/settings.json ~/dotfiles/vscode/settings.json

# 拡張機能リストのエクスポート
code --list-extensions > ~/dotfiles/vscode/extensions.txt

# 変更をコミット
cd ~/dotfiles
git add vscode/
git commit -m "Update VS Code settings"
git push
```

#### 新環境でインポート

```bash
# settings.jsonをコピー
cp ~/dotfiles/vscode/settings.json ~/.config/Code/User/settings.json

# 拡張機能を一括インストール
cat ~/dotfiles/vscode/extensions.txt | xargs -L 1 code --install-extension
```

### SSH設定

`ssh/config` ファイルを編集して、自分のサーバー情報を追加：

```bash
nano ~/dotfiles/ssh/config
```

```
Host my-server
    HostName 192.168.1.100
    User username
    IdentityFile ~/.ssh/id_ed25519
```

コピー：
```bash
mkdir -p ~/.ssh
cp ~/dotfiles/ssh/config ~/.ssh/config
chmod 600 ~/.ssh/config
```

## 📂 ディレクトリ構造

```
dotfiles/
├── README.md                    # このファイル
├── setup.sh                     # ブートストラップ（clone〜install.sh呼び出し）
├── setup-admin.sh               # 管理者が実行する（apt パッケージと /usr/local/bin のツール。単体で動く）
├── install.sh                   # メインセットアップ（Oh My Zsh・リンク・ツール選択）
├── CLAUDE.md                    # Claude Code向けガイド（uv/構造/規約）
├── .gitignore                   # Git除外設定
│
├── Shell設定
├── zshrc                        # 環境を判定して zsh/*.zsh を読み込むだけ
├── zsh/
│   ├── common.zsh               # どこでも使う設定（Oh My Zsh、Starship、fzf、Atuin、zoxide）
│   ├── host.zsh                 # ホスト専用（CUDA、pyenv、nvm、ccache、keychain）
│   └── container.zsh            # コンテナ専用（ROS 2、仮想環境を PATH の先頭へ）
├── lib/
│   ├── detect-env.sh            # ホストかコンテナかを判定（zsh と bash の両方から使う）
│   └── common.sh                # インストールスクリプト共通の関数（install_bin など）
├── .aliases                     # エイリアス集
├── .functions                   # カスタム関数集
│
├── エディタ設定
├── vimrc                        # vim設定
├── gitconfig                    # git設定（全員で同じにするもの。~/.gitconfig から読み込む）
│
├── 言語・ツール設定
├── npmrc                        # npm設定
├── cargo/
│   └── config.toml              # Rust/Cargo設定
├── cmake/
│   └── CMakeInit.cmake          # CMake共通設定
│
├── ツール設定
├── starship/
│   └── starship.toml            # Starshipプロンプト設定
│
├── VS Code設定
├── vscode/
│   ├── settings.json            # エディタ設定（要エクスポート）
│   └── extensions.txt           # 拡張機能リスト（要エクスポート）
│
├── SSH設定
├── ssh/
│   └── config                   # SSH接続設定（テンプレート）
│
├── Claude Code設定
├── claude/
│   ├── settings.json            # ~/.claude/settings.json にリンクされる個人設定
│   └── CLAUDE.md                # ~/.claude/CLAUDE.md にリンクされる個人の指示
│
├── テスト
├── tests/
│   ├── test-install.sh          # コンテナ用インストールの確認
│   ├── test-host.sh             # ホスト用インストールの確認（管理者／一般のアカウント）
│   └── test-c-cpp.sh            # C/C++ 環境の確認
│
├── インストールスクリプト
└── scripts/
    ├── install-node.sh          # Node.js
    ├── install-rust.sh          # Rust（オプション）
    ├── install-cli.sh           # rg・fd・bat・eza（apt）
    ├── install-c-cpp.sh         # C/C++
    ├── install-python.sh        # Python
    ├── install-claude-code.sh   # Claude Code
    ├── install-ml-tools.sh      # 機械学習ツール
    ├── install-starship.sh      # Starshipプロンプト
    ├── install-lazygit.sh       # lazygit
    ├── install-gh.sh            # GitHub CLI
    ├── install-zellij.sh        # Zellij
    ├── install-yazi.sh          # Yazi
    ├── install-marimo.sh        # marimoノートブック
    ├── install-typst.sh         # Typst組版システム
    ├── install-duckdb.sh        # DuckDB分析DB
    └── install-all.sh           # 全部まとめて
```

## 🔧 便利なコマンド・エイリアス

インストール後、以下のコマンドが使えるようになります：

### シェル効率化
```bash
# Atuin（シェル履歴検索）- メイン履歴ツール
Ctrl+R               # 高機能な履歴検索（同期・統計機能付き）
atuin stats          # コマンド使用統計を表示

# fzf（ファジーファインダー）
Ctrl+F               # コマンド履歴をファジー検索（代替）
Ctrl+T               # ファイルをファジー検索
Alt+C                # ディレクトリをファジー検索してcd

# Zoxide（スマートcd）
z dotfiles           # ~/dotfilesにジャンプ（頻繁に使う場所を学習）
z doc                # 最近使った*doc*を含むディレクトリにジャンプ
zi                   # インタラクティブ検索（fzf使用）
z -                  # 前のディレクトリに戻る
```

**注意**: Ctrl+R は Atuin が優先されます。fzf の履歴検索は Ctrl+F で使用できます。

### システム監視
```bash
gpustat              # GPU使用状況をリアルタイム表示
nvwatch              # nvidia-smiを1秒ごとに更新
htop                 # プロセス監視
```

### Python/機械学習
```bash
py                   # python3のショートカット
pip                  # pip3のショートカット
jlab                 # jupyter lab --no-browser
tb                   # tensorboard --logdir
mkvenv               # 仮想環境の簡単作成
```

### ファイル操作（rg・fd・bat・eza。apt で入る）
```bash
ls                   # eza（高速・カラフル）
ll                   # eza -lah
cat                  # bat（シンタックスハイライト）
grep                 # ripgrep（高速検索）
```

### Git
```bash
# lazygit（TUI Gitクライアント）
lg                   # lazygit 起動（エイリアス）

# GitHub CLI
gh auth login        # GitHubにログイン
gh pr create         # プルリクエスト作成
gh pr list           # プルリクエスト一覧
gh issue list        # イシュー一覧
gh repo clone <repo> # リポジトリをクローン

# 標準のgitエイリアスも設定済み
git st               # status
git co               # checkout
git br               # branch
git ci               # commit
```

### データ分析・ドキュメント
```bash
# marimo（リアクティブPythonノートブック）
marimo edit notebook.py  # ノートブックを編集
marimo edit              # 新規ノートブックを作成
marimo run notebook.py   # アプリとして実行
marimo tutorial intro    # チュートリアル

# DuckDB（インプロセス分析DB）
duckdb                             # インタラクティブシェル
duckdb mydb.duckdb                 # DBファイルを開く
duckdb -c "SELECT * FROM 'data.csv'"     # CSVを直接クエリ
duckdb -c "SELECT * FROM 'data.parquet'" # Parquetを直接クエリ

# Typst（モダン組版システム）
typst compile document.typ         # PDFにコンパイル
typst watch document.typ           # 変更を監視して自動コンパイル
typst compile document.typ --open  # コンパイル後にPDFを開く
```

### ターミナル・ファイル操作
```bash
# Zellij（ターミナルマルチプレクサ）
zellij               # 新しいセッションを開始
zellij attach        # 既存セッションにアタッチ
Ctrl+p               # ペインモード（ペイン分割・移動など）
Ctrl+t               # タブモード（タブ操作）
Ctrl+n               # 新しいペイン（ペインモード内）

# Yazi（ターミナルファイルマネージャ）
y                    # Yazi起動＋終了時にカレントディレクトリへ自動cd（推奨）
yazi                 # 通常起動（cd連携なし）
# Yazi内キー操作:
#   h/j/k/l または ←↓↑→  : 移動
#   Enter                  : ファイルを開く / ディレクトリに入る
#   Space                  : ファイルを選択
#   y                      : コピー
#   x                      : カット
#   p                      : ペースト
#   d                      : 削除
#   r                      : リネーム
#   q                      : 終了
```

### ビルド
```bash
make                 # 自動的に並列化（-j$(nproc)）
cmake-debug          # デバッグビルド設定
cmake-release        # リリースビルド設定
```

## 🧪 動作確認

セットアップ後、以下のコマンドで環境を確認できます：

```bash
# バージョン確認
zsh --version
node --version
npm --version
rustc --version
cargo --version
gcc --version
g++ --version
python3 --version
uv --version
starship --version
lazygit --version
gh --version
zellij --version
yazi --version
marimo --version
typst --version
duckdb --version

# インストール済みツール確認
which rg eza
which fd || which fdfind     # apt で入れると fdfind / batcat という名前になる（fd / bat のエイリアスあり）
which bat || which batcat
which nvtop htop
```

## 🐍 Python環境の使い方（uv）

このセットアップでは **`uv`** をメインのPython環境管理ツールとして使用します。
`pipx` や `python3 -m venv` は使いません。

| 目的 | コマンド |
| --- | --- |
| 仮想環境を作成 | `uv venv` |
| パッケージをインストール | `uv pip install <pkg>` |
| グローバルCLIツール | `uv tool install <tool>` |
| ツールを一時実行 | `uvx <tool>` |
| ツールをアップグレード | `uv tool upgrade <tool>` |

### グローバルツール（uv tool でインストール済み）

以下のツールはシステム全体で使用できます：

```bash
ipython              # 対話型Pythonシェル
jupyter lab          # JupyterLab（ブラウザで起動）
marimo               # リアクティブノートブック
black                # コードフォーマッター
ruff                 # 高速リンター
mypy                 # 型チェッカー
pytest               # テストフレームワーク
httpie               # HTTPクライアント
```

### 仮想環境の基本操作

#### 1. プロジェクトごとに仮想環境を作成

```bash
mkdir ~/my-ml-project
cd ~/my-ml-project
uv venv                    # .venv を作成
source .venv/bin/activate  # 有効化
```

#### 2. パッケージをインストール

```bash
uv pip install numpy pandas matplotlib seaborn scikit-learn

# PyTorchのインストール（CUDA 12.1対応）
uv pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121

# 開発ツール
uv pip install ipykernel tensorboard wandb
```

#### 3. requirements.txtの使用

```bash
# 現在の環境をエクスポート
uv pip freeze > requirements.txt

# 別の環境で再現
uv pip install -r requirements.txt
```

#### 4. 仮想環境を無効化

```bash
deactivate
```

### 実践的な使用例

#### 例1: 機械学習プロジェクト

```bash
mkdir ~/ml-experiments && cd ~/ml-experiments
uv venv && source .venv/bin/activate

uv pip install torch torchvision numpy pandas matplotlib \
               scikit-learn tensorboard wandb tqdm ipykernel

# JupyterLabのカーネルとして登録
python -m ipykernel install --user --name=ml-experiments

# JupyterLabを起動（グローバルのJupyter使用）
jupyter lab
# JupyterLab内でカーネルを「ml-experiments」に変更して使用
```

#### 例2: Webアプリ開発

```bash
mkdir ~/flask-app && cd ~/flask-app
uv venv && source .venv/bin/activate

uv pip install flask flask-cors flask-sqlalchemy
uv pip freeze > requirements.txt
python app.py
```

#### 例3: データ分析プロジェクト

```bash
mkdir ~/data-analysis && cd ~/data-analysis
uv venv && source .venv/bin/activate

uv pip install pandas numpy matplotlib seaborn plotly
jupyter lab
```

### Poetry を使った高度な管理

`poetry`もインストール済みです（`uv tool install poetry` で入ります）：

```bash
cd ~/projects
poetry new my-project
cd my-project

poetry add numpy pandas torch
poetry add --group dev pytest black ruff
poetry shell
poetry run python main.py
```

### VS Code での仮想環境の使用

1. プロジェクトをVS Codeで開く
   ```bash
   cd ~/my-ml-project
   code .
   ```

2. Pythonインタープリターを選択
   - `Ctrl+Shift+P` → `Python: Select Interpreter`
   - `.venv/bin/python`を選択

3. VS Codeのターミナルを開くと、自動的に仮想環境が有効化されます

### よくある質問

**Q: 毎回`source .venv/bin/activate`するのが面倒**

A: プロジェクトのディレクトリに入ると自動で有効化するように`.zshrc`に設定を追加：

```bash
# .zshrcに追加
function cd() {
  builtin cd "$@"
  if [[ -f .venv/bin/activate ]]; then
    source .venv/bin/activate
  fi
}
```

**Q: どの仮想環境が有効化されているか確認したい**

```bash
# 環境名がプロンプトに表示される
(.venv) username@hostname:~/project$

# または
which python
# 出力: /home/username/project/.venv/bin/python
```

**Q: 仮想環境を削除したい**

```bash
# 仮想環境を無効化してから削除
deactivate
rm -rf .venv
```

**Q: グローバルにインストールしたいツールがある**

```bash
# uv toolを使用（推奨）
uv tool install package-name

# 例: yt-dlpをグローバルにインストール
uv tool install yt-dlp
# または一時実行
uvx yt-dlp
```

### ベストプラクティス

1. **プロジェクトごとに仮想環境を作成**
   - 依存関係の衝突を防ぐ
   - プロジェクトの再現性を確保

2. **`.venv`をgitignoreに追加**
   ```bash
   echo ".venv/" >> .gitignore
   ```

3. **requirements.txtまたはpyproject.tomlを管理**
   - チームでの共有や再現に必須

4. **JupyterLabのカーネルを登録**
   - プロジェクトごとの環境を使い分け

5. **グローバルツールは uv tool で管理**
   - システムを汚さず、独立した環境を保つ

## 🌐 複数環境での使用

### クラウドGPU環境（Vast.ai, Lambda Labs等）

```bash
# SSH接続後すぐに実行
git clone https://github.com/tomo0623/dotfiles-public.git ~/dotfiles
cd ~/dotfiles
./install.sh
# → "8"を選択（機械学習・データツール）
```

## 📝 更新とカスタマイズ

### dotfilesの更新

```bash
cd ~/dotfiles
git pull

# 設定を再適用（必要に応じて）
source ~/.zshrc
```

`git pull` が、`gitconfig` のエラーで止まったときは、[トラブルシューティング](#git-pull-が-gitconfig-のエラーで止まる)を見てください。

### 自分用にカスタマイズする

設定を変更して管理したい場合は、このリポジトリを fork し、自分のリポジトリとして運用してください。

## 🐛 トラブルシューティング

### install.shに実行権限がない

```bash
# エラー: bash: ./install.sh: 許可がありません
cd ~/dotfiles
chmod +x install.sh
chmod +x scripts/*.sh  # 全スクリプトに権限付与
./install.sh
```

### Rustのインストールでlinker `cc` not foundエラー

Rustのツールをビルドするには、Cコンパイラが必要です。

```bash
# C/C++環境を先にインストール
cd ~/dotfiles/scripts
./install-c-cpp.sh
./install-rust.sh
```

**注意**: `./install.sh`の選択肢3（Rust）や、9（すべて）で Rust に `y` と答えると、自動的にC/C++環境が先にインストールされます。
管理者権限の無いアカウントでは、C コンパイラが入るまで Rust は「管理者の対応待ち」になります。

### Python: externally-managed-environmentエラー

Ubuntu 24.04以降はPEP 668によりシステムPythonへの直接インストールが禁止されています。

**対応済み**: スクリプトは自動的に以下を使用します：

- グローバルツール: `uv tool install` を使用
- 開発ライブラリ: 仮想環境を推奨

**機械学習プロジェクトの開始方法**:
```bash
# プロジェクトごとに仮想環境を作成
mkdir ~/my-ml-project && cd ~/my-ml-project
uv venv
source .venv/bin/activate

# ライブラリをインストール
uv pip install torch torchvision numpy pandas matplotlib
```

### Node.jsが見つからない

nvmの環境変数が読み込まれていない可能性があります。

```bash
# nvmを手動でロード
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# Node.jsバージョン確認
node --version

# .zshrcを再読み込み
source ~/.zshrc
```

### zshがデフォルトシェルにならない

```bash
# 手動で変更
chsh -s $(which zsh)
# ログアウト→再ログイン
```

`chsh` が失敗するアカウント（LDAP など）では、[ログインシェル（zsh）](#ログインシェルzsh)の方法を使います。

### 「管理者の対応を待っているもの」と表示された

全員で共有するもの（apt パッケージか、`/usr/local/bin` のツール）が足りません。不足しているものと、管理者に頼むコマンドは、いつでも次で表示できます（sudo 不要）。

```bash
bash ~/dotfiles/setup-admin.sh --check
```

### git pull が gitconfig のエラーで止まる

次のように出て、取り込めないことがあります。

```
error: Your local changes to the following files would be overwritten by merge:
	gitconfig
Please commit your changes or stash them before you merge.
```

以前の作りでは、dotfiles の `gitconfig` に、自分の名前とメールアドレスを直接書き込んでいました。いまは、そこに書かない作りに変わったので、手元の書き換えと、新しい版が重なります。次の順に直します。

1. いまの名前とメールアドレスを、控える。

```bash
git config user.name && git config user.email
```

2. 手元の書き換えを捨てて、取り込む。

```bash
cd ~/dotfiles && git checkout gitconfig && git pull
```

3. 基本の設定を、もう一度動かす（`~/.gitconfig` を、dotfiles へのリンクから、自分のファイルに替える。道具は、入れ直さない）。

```bash
bash ~/dotfiles/install.sh --select 1
```

4. 控えた名前とメールアドレスを入れる（`自分の名前` と `自分のメールアドレス` は、替える）。

```bash
git config --global user.name "自分の名前"
```

```bash
git config --global user.email "自分のメールアドレス"
```

5. 確かめる。`~/.gitconfig` に名前が入り、dotfiles に差分が無ければ、済みです。

```bash
git config --global user.name && git -C ~/dotfiles status --short
```

- 2 のあと、4 が済むまでは、名前とメールアドレスが無い状態です。その間にコミットすると、Git が「設定してください」と言って止まります（壊れは、しません）。
- 3 を飛ばして 4 だけ行っても、コミットはできます。ただし、名前は、また dotfiles の `gitconfig` に書き込まれます（`~/.gitconfig` が、リンクのままのため）。次に `gitconfig` が更新されたときに、同じエラーになります。
- `git lfs install` を使っていた人は、3 のあとで、もう一度実行します（その設定も、dotfiles の `gitconfig` に書き込まれていて、2 で消えるため）。
- コンテナの中では、この手順は要りません（コンテナでは、dotfiles は `~/.gitconfig` に触りません）。

### npm/Node.jsのパスが通らない

```bash
# .zshrcを再読み込み
source ~/.zshrc

# nvmの手動ロード
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
```

### Rustのパスが通らない

```bash
# .zshrcを再読み込み
source ~/.zshrc

# Cargoの手動ロード
source "$HOME/.cargo/env"
```

### VS Code拡張機能が見つからない

```bash
# 手動で一括インストール
cat ~/dotfiles/vscode/extensions.txt | xargs -L 1 code --install-extension
```

### GPUが認識されない

```bash
# NVIDIAドライバの確認
nvidia-smi

# CUDA環境変数の確認
echo $CUDA_HOME
echo $PATH | grep cuda
```

## 🔒 セキュリティに関する注意

### 公開リポジトリにpushしてはいけないもの

- ❌ SSH秘密鍵（`.ssh/id_rsa`, `.ssh/id_ed25519`）
- ❌ APIキー、トークン、パスワード
- ❌ 個人情報（メールアドレス、電話番号等）
- ❌ 会社の機密情報

`.gitignore` で除外されていますが、念のため確認してください。

## 📚 参考リンク

- [Oh My Zsh](https://ohmyz.sh/)
- [Starship](https://starship.rs/)
- [lazygit](https://github.com/jesseduffield/lazygit)
- [GitHub CLI](https://cli.github.com/)
- [Zellij](https://zellij.dev/)
- [Yazi](https://yazi-rs.github.io/)
- [marimo](https://marimo.io/)
- [Typst](https://typst.app/)
- [DuckDB](https://duckdb.org/)
- [nvm (Node Version Manager)](https://github.com/nvm-sh/nvm)
- [rustup](https://rustup.rs/)
- [pyenv](https://github.com/pyenv/pyenv)
- [poetry](https://python-poetry.org/)

## 📄 ライセンス

MIT License - 自由に使用・改変・配布できます（無保証）。

---

**Happy Coding! 🚀**
