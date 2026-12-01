# CMake共通初期設定

# C++標準の設定
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# C標準の設定
set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)

# エクスポートコンパイルコマンド（LSP用）
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# カラー出力
set(CMAKE_COLOR_DIAGNOSTICS ON)

# 警告レベル
if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang")
    add_compile_options(-Wall -Wextra -Wpedantic)
endif()

# デバッグビルド時の最適化
if(CMAKE_BUILD_TYPE MATCHES Debug)
    add_compile_options(-O0 -g3)
endif()

# リリースビルド時の最適化
if(CMAKE_BUILD_TYPE MATCHES Release)
    add_compile_options(-O3 -march=native)
endif()
