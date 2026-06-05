# DevEnv Setup — 文档体系说明

## 文档分工

本目录是**开发者参考手册**（面向人类），与主 Skill 文件（面向 AI）有明确分工：

| | [SKILL.md](../SKILL.md) | `docs/`（本目录） |
|---|---|---|
| **受众** | AI 在执行 `setup <语言>` 时按步骤读取 | **人类开发者**日常查阅 |
| **内容** | Step-by-Step 安装命令、每步注意事项/陷阱、错误恢复 | 版本选择建议、常用命令速查、工具对比、IDE 配置、FAQ |
| **场景** | "帮我装 Python" → AI 自动执行 | "pyenv 有哪些命令？" → 自己查表 |

**简单说：** AI 负责装好环境，你负责用好环境。需要的命令和对比都在这里。

## 语言指南

| 语言 | 文档 | 内容概要 |
|------|------|---------|
| **Python** | [`python-guide.md`](python-guide.md) | pyenv 命令速查、版本选择、pip vs uv、虚拟环境、镜像配置 |
| **Java** | [`java-guide.md`](java-guide.md) | SDKMAN 命令、JDK 发行版对比、Maven vs Gradle、IDE 配置 |
| **Node.js** | [`nodejs-guide.md`](nodejs-guide.md) | nvm 命令、版本选择、pnpm vs yarn vs npm、.nvmrc 配置 |
| **Go** | [`go-guide.md`](go-guide.md) | Go 命令速查、GOROOT vs GOPATH、镜像配置、版本切换 |
| **Rust** | [`rust-guide.md`](rust-guide.md) | rustup 命令、工具链选择、crates.io 镜像、项目结构 |
| **C/C++** | [`cpp-guide.md`](cpp-guide.md) | 编译器方案、CMake 命令、vcpkg、C++ 标准版本对照 |

## 快速开始

```bash
# 配置环境？在你的 AI 助手中说：
setup python
# 或 setup java / setup node / setup go / setup rust / setup c++

# 查看当前环境？
devenv diagnose

# 不知道配哪个？说：
setup devenv
```

AI 会自动检测系统、安装版本管理器、配置镜像、写入 Shell 环境——你只需选择一个版本。
