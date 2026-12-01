#!/bin/bash
# C/C++開発環境のテストスクリプト

set -e

echo "=== C/C++ 開発環境テスト ==="

# 一時ディレクトリ作成
TEMP_DIR=$(mktemp -d)
cd "$TEMP_DIR"

echo "1. C プログラムのコンパイルテスト..."
cat > test.c << 'EOF'
#include <stdio.h>
int main() {
    printf("Hello from C!\n");
    return 0;
}
EOF
gcc test.c -o test_c
./test_c

echo "2. C++ プログラムのコンパイルテスト..."
cat > test.cpp << 'EOF'
#include <iostream>
int main() {
    std::cout << "Hello from C++!" << std::endl;
    return 0;
}
EOF
g++ test.cpp -o test_cpp
./test_cpp

echo "3. CMake プロジェクトのテスト..."
mkdir cmake_test && cd cmake_test
cat > CMakeLists.txt << 'EOF'
cmake_minimum_required(VERSION 3.10)
project(TestProject)
add_executable(hello hello.cpp)
EOF
cat > hello.cpp << 'EOF'
#include <iostream>
int main() {
    std::cout << "Hello from CMake!" << std::endl;
    return 0;
}
EOF
cmake -B build -G Ninja
cmake --build build
./build/hello

echo "4. Protocol Buffers のテスト..."
cd "$TEMP_DIR"
cat > person.proto << 'EOF'
syntax = "proto3";
message Person {
  string name = 1;
  int32 id = 2;
}
EOF
protoc --cpp_out=. person.proto
echo "protoc 動作確認: person.pb.h と person.pb.cc が生成されました"

# クリーンアップ
cd
rm -rf "$TEMP_DIR"

echo ""
echo "✅ すべてのテストが正常に完了しました"
