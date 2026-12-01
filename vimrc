" ===============================================
" Vim Configuration
" ===============================================

" 基本設定
set nocompatible              " Vi互換モードを無効化
set encoding=utf-8            " 文字コード
set fileencoding=utf-8        " ファイル保存時の文字コード

" 表示設定
syntax on                     " シンタックスハイライト
set number                    " 行番号表示
set ruler                     " カーソル位置表示
set showmatch                 " 対応する括弧をハイライト
set matchtime=1               " 括弧ハイライトの時間
set showcmd                   " 入力中のコマンド表示
set laststatus=2              " ステータスライン表示
set wildmenu                  " コマンドライン補完
set wildmode=longest:full,full

" インデント設定
set autoindent                " 自動インデント
set smartindent               " スマートインデント
set tabstop=4                 " タブ幅
set shiftwidth=4              " シフト幅
set expandtab                 " タブをスペースに展開
set smarttab                  " 行頭の余白でTabを押すとshiftwidth分のスペース

" 検索設定
set incsearch                 " インクリメンタルサーチ
set hlsearch                  " 検索結果をハイライト
set ignorecase                " 検索時に大文字小文字を無視
set smartcase                 " 大文字が含まれる場合は区別

" 編集設定
set backspace=indent,eol,start " バックスペースの挙動
set clipboard=unnamedplus      " システムクリップボードを使用
set mouse=a                    " マウス有効化

" バックアップ・スワップ
set nobackup                  " バックアップファイルを作らない
set noswapfile                " スワップファイルを作らない

" カラースキーム
set background=dark
colorscheme default

" カーソル行のハイライト
set cursorline

" ファイルタイプ別の設定
filetype plugin indent on

" Python用設定
autocmd FileType python setlocal tabstop=4 shiftwidth=4 expandtab

" C/C++用設定
autocmd FileType c,cpp setlocal tabstop=4 shiftwidth=4 expandtab

" HTML/CSS/JS用設定
autocmd FileType html,css,javascript setlocal tabstop=2 shiftwidth=2 expandtab

" キーマッピング
" Escキーを素早く押せるように
inoremap jj <Esc>

" 検索結果のハイライトを解除
nnoremap <Esc><Esc> :nohlsearch<CR>

" ウィンドウ分割の移動を簡単に
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" ステータスラインのカスタマイズ
set statusline=%F%m%r%h%w\ [FORMAT=%{&ff}]\ [TYPE=%Y]\ [POS=%l,%v][%p%%]
