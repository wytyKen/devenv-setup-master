# C/C++ 开发环境配置指南

## 编译器方案

C/C++ 的编译器与操作系统耦合较深，没有类似 pyenv/nvm 的版本管理器。按平台推荐：

| 平台 | 编译器 | 推荐版本要求 |
|------|--------|-------------|
| macOS | Xcode CLT (clang) | 随 Xcode 更新，通常支持 C++20/23 |
| Linux (Debian/Ubuntu) | gcc/g++ | gcc ≥ 11（C++17），gcc ≥ 13（C++20） |
| Linux (Fedora) | gcc/g++ | 较新版本，gcc 通常 ≥ 13 |
| Linux (Arch) | gcc/g++ | 最新版本，gcc 通常 ≥ 14 |

### macOS：Xcode Command Line Tools

```bash
# 安装
xcode-select --install

# 验证
clang --version  # 会显示 "Apple clang version xx"
```

macOS 上 `gcc` 是 `clang` 的符号链接，输出会显示 `Apple clang`，这是正常的。

### Linux：gcc/g++

**Debian/Ubuntu：**
```bash
sudo apt update && sudo apt install -y build-essential gdb
```

**Fedora：**
```bash
sudo dnf groupinstall -y "Development Tools"
sudo dnf install -y gcc gcc-c++ gdb
```

**Arch：**
```bash
sudo pacman -S --needed --noconfirm base-devel gcc gdb
```

> 🔍 检查 gcc 版本：`gcc --version`。C++17 需要 ≥ 7，C++20 需要 ≥ 10，C++23 需要 ≥ 13。

## 构建系统：CMake

CMake 是 C/C++ 最主流的构建系统生成器（不是编译器）。

### 常用命令速查

| 命令 | 说明 |
|------|------|
| `cmake --version` | 查看版本 |
| `cmake -B build -S .` | 配置项目（生成构建文件到 build/ 目录） |
| `cmake --build build` | 编译项目 |
| `cmake --build build -j$(nproc)` | 并行编译（用所有 CPU 核心） |
| `cmake --install build` | 安装编译产物（CMake 3.15+） |

### CMakeLists.txt 最小模板

```cmake
cmake_minimum_required(VERSION 3.22)
project(MyProject LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_executable(my_app main.cpp)
```

⚠️ `cmake_minimum_required` 版本不要设得太高（< 3.22 兼容老系统），也不要用旧版 2.x。

## 包管理器：vcpkg（可选）

vcpkg 是微软维护的跨平台 C/C++ 包管理器，用于安装第三方库（fmt、Boost、OpenCV、nlohmann-json 等）。

### 常用命令

| 命令 | 说明 |
|------|------|
| `vcpkg install fmt` | 安装 fmt 库 |
| `vcpkg remove fmt` | 移除 |
| `vcpkg list` | 列出已安装包 |
| `vcpkg search json` | 搜索包 |
| `vcpkg update` | 检查更新 |

### 配合 CMake 使用

```bash
cmake -B build -S . \
  -DCMAKE_TOOLCHAIN_FILE=~/.devtools/cpp/vcpkg/scripts/buildsystems/vcpkg.cmake
```

在 `CMakeLists.txt` 中：
```cmake
find_package(fmt CONFIG REQUIRED)
target_link_libraries(my_app PRIVATE fmt::fmt)
```

### 理解 C++ 标准版本

| 标准 | 编译器要求 | 重要特性 |
|------|-----------|---------|
| C++11 (2011) | gcc ≥ 4.8 | 自动类型推导 auto、智能指针、lambda |
| C++14 (2014) | gcc ≥ 5 | 泛型 lambda、返回值类型推导 |
| C++17 (2017) | gcc ≥ 7 ⭐ | `std::optional`、`std::variant`、结构化绑定、`if constexpr` |
| C++20 (2020) | gcc ≥ 10 ⭐ | 概念(concept)、范围(range)、协程(coroutine)、模块(module) |
| C++23 (2023) | gcc ≥ 13 | `std::expected`、`std::print`、`if consteval` |

新项目建议从 **C++20** 起步。

## IDE 配置建议

**VS Code:**
- 安装 "C/C++" Extension (ms-vscode.cpptools)
- 安装 "CMake Tools" Extension
- `Ctrl+Shift+P` → `CMake: Select Kit` → 选择你的编译器

**CLion (JetBrains):**
- 自动检测 CMake 和编译器
- `Settings → Build → CMake` 可配置 toolchain 和生成器

**Neovim:**
- `clangd`（LSP）+ `nvim-cmp`（补全）

## 常见问题

**Q: `gcc` 报 `stdio.h: No such file or directory`？**
A: 缺少标准库头文件。Linux 上装 `build-essential`，macOS 上装 Xcode CLT。

**Q: `fatal error: 'iostream' file not found`？**
A: 同上——标准库头文件缺失，不是代码问题。

**Q: CMake 找不到 vcpkg 安装的包？**
A: 确认在 `cmake` 命令中传入了 `-DCMAKE_TOOLCHAIN_FILE=.../vcpkg.cmake`。

**Q: 编译速度太慢？**
A: C++ 编译慢是常态。优化手段：
- 使用 `ccache`（缓存编译结果）
- 用 `-j$(nproc)` 并行编译
- 使用预编译头（PCH）
- 考虑用 `ninja` 替代 `make` 作为 CMake generator

**Q: macOS 上 `xcode-select --install` 点了取消怎么办？**
A: 清理后重试：
```bash
sudo rm -rf /Library/Developer/CommandLineTools
xcode-select --install
```
