# Rust 开发环境配置指南

## 版本管理：rustup

### 为什么用 rustup？

- ✅ 官方唯一推荐的工具链管理器，**没有其他选项**
- ✅ 同时管理 rustc、cargo、rustfmt、clippy、rust-analyzer
- ✅ 支持 stable / beta / nightly 三通道并行安装
- ✅ 一键切换版本：`rustup default stable`
- ✅ 自动更新：`rustup update`

### 常用命令速查

| 命令 | 说明 |
|------|------|
| `rustc --version` | 查看 rustc 版本 |
| `cargo --version` | 查看 cargo 版本 |
| `rustup show` | 查看已安装的工具链 |
| `rustup default stable` | 设为稳定版 |
| `rustup update` | 更新所有工具链 |
| `rustup component add rustfmt` | 安装代码格式化 |
| `rustup component add clippy` | 安装 lint 检查 |
| `cargo new <project>` | 创建新项目 |
| `cargo build` | 编译 |
| `cargo run` | 编译并运行 |
| `cargo test` | 运行测试 |
| `cargo fmt` | 格式化代码 |
| `cargo clippy` | 代码质量检查 |
| `cargo add <crate>` | 添加依赖（Cargo 编辑） |

### 工具链选择

| 通道 | 说明 | 推荐场景 |
|------|------|---------|
| **stable** ⭐ | 每 6 周发布一次，生产就绪 | **日常首选**，99% 项目用这个 |
| beta | 下一版 stable 的预览 | 提前测试兼容性 |
| nightly | 每日构建，含不稳定特性 | 实验性功能（`#![feature]`）/ 嵌入式 `no_std` |

**不推荐**新建项目选 nightly——特性随时可能 break。

### 项目结构

```
my-project/
├── Cargo.toml       # 项目清单（依赖 + 元数据）
├── Cargo.lock       # 依赖锁文件（自动生成，提交到 VCS）
└── src/
    └── main.rs      # 入口文件
```

**关键文件：**
- `Cargo.toml`：类似 `package.json` 或 `pom.xml`，声明依赖和项目信息
- `Cargo.lock`：类似 `package-lock.json`，锁定具体版本号——**必须提交到 git**

### 国内镜像加速

```bash
# crates.io 国内镜像（配置后 cargo build 下载依赖极快）
mkdir -p ~/.devtools/rust/cargo
cat > ~/.devtools/rust/cargo/config.toml << 'EOF'
[source.crates-io]
replace-with = "ustc"

[source.ustc]
registry = "sparse+https://mirrors.ustc.edu.cn/crates.io-index/"
EOF
```

⚠️ Rust 1.68+ 支持稀疏协议（`sparse+https://`），比旧版 git 协议快 5-10 倍。确认你的 Rust 版本 ≥ 1.68。

### 常用工具

```bash
# 已随 rustup 安装：
#   rustfmt  — 代码格式化
#   clippy   — Lint 检查
#   rust-analyzer — LSP（IDE 支持）

# cargo 子命令扩展
cargo install cargo-edit       # cargo add / remove / upgrade
cargo install cargo-watch      # 文件变更自动重新编译
cargo install cargo-tarpaulin  # 测试覆盖率
cargo install cargo-audit      # 依赖安全审计
```

### IDE 配置建议

**VS Code:**
- 安装 Extension: "rust-analyzer"（官方推荐，不是旧版 "Rust"）
- 自动启用：打开 `.rs` 文件即自动激活补全/跳转/类型提示

**JetBrains (CLion / IntelliJ):**
- 安装插件: "Rust"（IntelliJ Rust）
- 自动检测 toolchain，无需手动配置

**Neovim:**
- 推荐 LSP 配置：`rust-analyzer` + `mason.nvim`

### 常见问题

**Q: `cargo build` 第一次编译很慢？**
A: 这是正常的。Rust 编译较慢（尤其是泛型代码）。后续增量编译会快很多。可以使用 `cargo check` 替代 `cargo build` 来只检查类型（更快）。

**Q: `cargo build` 下载依赖极慢？**
A: 检查 `~/.devtools/rust/cargo/config.toml` 中 USTC 镜像是否配置正确。确认使用了 `sparse+https://` 协议。

**Q: 需要同时用 stable 和 nightly？**
A:
```bash
rustup install nightly
rustup default stable          # 默认用 stable
rustup run nightly cargo build # 临时用 nightly 编译
```

**Q: 为什么 `rustc` 找不到？**
A: 确认 `~/.zshrc` 已 source `~/.devtools/rust/cargo/env`：
```bash
. "$HOME/.devtools/rust/cargo/env"
```
