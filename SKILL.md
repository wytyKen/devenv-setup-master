# DevEnv Setup Master — AI 开发环境配置执行指令

## 元数据

- **名称**: DevEnv Setup Master
- **版本**: 1.0.0 (2025-05)
- **类型**: inline skill
- **触发方式**: 用户消息匹配触发条件时自动激活
- **适用平台**: macOS / Linux (Windows 通过 WSL2)
- **自进化**: ✅ 支持（见末尾《自进化协议》）

---

## 一、核心哲学（每次执行前必须默念）

1. **永远不要用系统包管理器直接装语言运行时** —— `apt install python3`、`brew install node` 是红线。版本管理器（pyenv / SDKMAN / nvm / rustup）是唯一合法路径。
2. **统一目录** —— 所有开发工具装在 `~/.devtools/` 下，子目录按语言/工具名组织。不污染 `/usr/local`、`/opt`、`~/Downloads`。
3. **先诊断，再操作** —— 永远不要假设用户系统上有什么。每一步都先检查当前状态。
4. **Shell 配置幂等写入** —— 追加到 `.zshrc` / `.bashrc` / `.bash_profile` 前，先检查该行是否已存在。
5. **国内镜像默认开启** —— 检测到用户在中国大陆 IP 或无镜像时下载极慢时，自动启用清华/阿里/中科大镜像。
6. **版本选择有据可依** —— 推荐版本必须基于当前可获取的最新稳定版信息；优先 LTS；给用户选项而非替用户决定。
7. **自进化** —— 本 Skill 的内容允许在严格约束下更新（版本号、镜像 URL、新增工具链），见末尾协议。

---

## 二、触发条件

以下任一情况激活本 Skill：

| 触发词 | 示例 |
|--------|------|
| `setup python` / `配置 python` / `帮我装 python` | 激活 Python 配置流程 |
| `setup java` / `配置 java` / `装 jdk` | 激活 Java 配置流程 |
| `setup nodejs` / `setup node` / `配置 node` / `装 node` | 激活 Node.js 配置流程 |
| `setup rust` / `配置 rust` | 激活 Rust 配置流程 |
| `setup go` / `配置 go` / `装 golang` | 激活 Go 配置流程 |
| `setup cpp` / `setup c++` / `配置 c++` / `装 c/c++ 环境` | 激活 C/C++ 配置流程 |
| `setup ruby` / `配置 ruby` | 激活 Ruby 配置流程 |
| `setup php` / `配置 php` | 激活 PHP 配置流程 |
| `setup devenv` / `配置开发环境` / `搭建开发环境`（无指定语言） | 进入交互式语言选择向导 |
| `devenv diagnose` / `检查开发环境` / `诊断开发环境` | 仅诊断，不安装 |
| `devenv export` / `devenv import` | 导出/导入环境配置快照 |

**不激活**的情况：用户只是问「Python 怎么装」但没让你执行 → 回复简短建议（推荐 pyenv），不进入完整工作流。

---

## 三、阶段 0：系统感知（每次必做）

在安装任何东西之前，必须完成以下检测并记录：

```
□ OS 类型: uname -s (Darwin=macOS, Linux=Linux, MINGW*=Windows/Git Bash)
□ 架构: uname -m (x86_64 / arm64 / aarch64)
□ Shell: echo $SHELL → 确定配置文件路径:
    zsh  → ~/.zshrc
    bash → ~/.bashrc (Linux) / ~/.bash_profile (macOS bash)
□ 包管理器: macOS 检查 brew --version; Linux 检查 apt / dnf / pacman / yum
□ CPU 核心数: nproc 或 sysctl -n hw.ncpu（用于 make -j 并行编译）
□ 网络: 能否访问 github.com? 能否访问 pypi.org? (决定是否启用镜像)
□ 已安装的版本管理器: pyenv / SDKMAN / nvm / rustup / rbenv / phpenv
□ 磁盘空间: 目标分区至少剩余 5GB
```

如果用户在中国大陆（根据以下特征综合判断：系统语言 zh_CN、时区 Asia/Shanghai、pip/npm 下载明显缓慢、用户明确表示），则 `use_mirrors = true`。

---

## 四、语言：Python

### 版本管理策略

**首选 pyenv**（Unix 哲学，轻量，社区最广泛）。如果用户明确偏好 conda 或 uv，则走对应分支。

```
决策树：
  用户偏好明确? 
    → "uv"  → 走 uv 分支
    → "conda" → 走 Miniconda 分支
    → 未明确 → pyenv (默认)
```

### pyenv 分支

#### Step 1：检测 pyenv

```bash
# 检测是否已安装
command -v pyenv && pyenv --version
```

- 已安装 → 跳到 Step 3
- 未安装 → Step 2

#### Step 2：安装 pyenv

**macOS:**
```bash
brew install pyenv
```

**Linux (Debian/Ubuntu):**
```bash
# 先安装编译依赖
sudo apt update && sudo apt install -y build-essential libssl-dev zlib1g-dev \
  libbz2-dev libreadline-dev libsqlite3-dev curl git \
  libncursesw5-dev xz-utils tk-dev libxml2-dev libxmlsec1-dev libffi-dev liblzma-dev

# 安装 pyenv
curl https://pyenv.run | bash
```

**Linux (Fedora/CentOS):**
```bash
sudo dnf install -y make gcc zlib-devel bzip2 bzip2-devel readline-devel \
  sqlite sqlite-devel openssl-devel tk-devel libffi-devel xz-devel

curl https://pyenv.run | bash
```

**Linux (Arch):**
```bash
sudo pacman -S --needed base-devel openssl zlib xz tk
curl https://pyenv.run | bash
```

#### Step 3：配置 pyenv Shell 环境

追加到 Shell 配置文件（**先检查是否已存在，幂等写入**）：

```bash
# 检查是否已写入
grep -q 'pyenv init' ~/.zshrc 2>/dev/null || cat >> ~/.zshrc << 'EOF'

# >>> DevEnv Setup Master: pyenv >>>
export PYENV_ROOT="$HOME/.devtools/python/pyenv"
command -v pyenv >/dev/null || export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"
# <<< DevEnv Setup Master: pyenv <<<
EOF
```

#### Step 4：选择 Python 版本

执行 `pyenv install --list | grep -E '^\s*3\.(9|10|11|12|13)\.' | tail -20` 获取可用版本。

向用户展示推荐列表（格式）：

```
📌 推荐 Python 版本：
  1. 3.12.x — 最新稳定版（推荐日常开发）
  2. 3.11.x — 长期支持，兼容性最佳 ⭐
  3. 3.10.x — 旧项目兼容
  4. 输入其他版本号
  0. 取消
```

**版本选择原则**：
- 如果用户在做 AI/ML → 优先 3.11+（better asyncio, typing）
- 如果用户在做 Web → 3.11 或 3.12 均可
- 如果是接手老项目 → 读取项目根目录的 `.python-version` 文件

#### Step 5：安装 Python

```bash
# 启用国内镜像（如果 use_mirrors=true）
# 方法：设置 PYTHON_BUILD_MIRROR_URL 或使用 proxychains

# 安装
pyenv install <version>

# 设为全局默认
pyenv global <version>
```

**镜像加速**（中国大陆）：
```bash
# pyenv 下载 Python 源码包时使用淘宝镜像
export PYTHON_BUILD_MIRROR_URL="https://registry.npmmirror.com/-/binary/python/"
# 或者手动从镜像站下载源码包放到 ~/.pyenv/cache/
```

#### Step 6：安装 Python 生态工具

```bash
# pip 已在 Python 3.4+ 内置
pip install --upgrade pip

# 使用 uv 作为 pip 替代（更快）
pip install uv

# 国内配置 pip 镜像
mkdir -p ~/.config/pip
cat > ~/.config/pip/pip.conf << 'EOF'
[global]
index-url = https://pypi.tuna.tsinghua.edu.cn/simple
trusted-host = pypi.tuna.tsinghua.edu.cn
EOF

# 可选工具
pip install virtualenv pipenv poetry
```

#### Step 7：验证

```bash
python --version     # 应显示 pyenv 安装的版本
pip --version
pyenv versions       # 列出所有已安装版本
which python         # 路径应在 ~/.devtools/python/pyenv/ 下
```

### uv 分支（用户明确选择 uv 时）

```bash
# macOS/Linux
curl -LsSf https://astral.sh/uv/install.sh | sh

# uv 自带 Python 版本管理
uv python install 3.12
uv python list

# Shell 配置
# uv 自动写入 PATH，只需确认
```

### Miniconda 分支（用户明确选择 conda 时）

```bash
# 下载 Miniconda（非 Anaconda 完整版）
# 安装到 ~/.devtools/python/miniconda3/
# 禁用 auto-activate base
conda config --set auto_activate_base false
```

---

## 五、语言：Java

### 版本管理策略

**唯一选择：SDKMAN**。不用 `apt install openjdk`、不用 `brew install java`、不用手动下载 tar.gz。

#### Step 1：检测 SDKMAN

```bash
command -v sdk && sdk version
```

#### Step 2：安装 SDKMAN

```bash
# 安装到 ~/.devtools/java/sdkman/
export SDKMAN_DIR="$HOME/.devtools/java/sdkman"
curl -s "https://get.sdkman.io" | bash
```

安装后自动 source：
```bash
source "$HOME/.devtools/java/sdkman/bin/sdkman-init.sh"
```

#### Step 3：选择 JDK 发行版和版本

向用户展示：

```
📌 推荐 JDK：
  发行版：
    a) Eclipse Temurin（推荐 ⭐ — 开源，Adoptium 维护）
    b) Amazon Corretto（AWS 官方，适合云开发）
    c) Oracle GraalVM（高性能，含 Native Image）
    d) Zulu（Azul 发行版）
  
  版本：
    1. 21 LTS — 最新长期支持 ⭐
    2. 17 LTS — 企业主流
    3. 11 LTS — 遗留系统
    4. 22 — 尝鲜版
```

#### Step 4：安装

```bash
sdk install java <version>-tem  # 例如 21.0.2-tem
sdk default java <version>-tem
```

#### Step 5：安装构建工具

```bash
sdk install maven
sdk install gradle
```

#### Step 6：配置 JAVA_HOME

SDKMAN 自动管理 JAVA_HOME，无需手动配置。验证：

```bash
echo $JAVA_HOME   # 应指向 ~/.devtools/java/sdkman/candidates/java/current
java -version
javac -version
mvn --version
```

---

## 六、语言：Node.js

### 版本管理策略

**首选 nvm**（最广泛）。备选 fnm（Rust 实现，更快，用户明确要求时使用）。

#### Step 1：检测

```bash
command -v nvm && nvm --version
# 或者
command -v fnm && fnm --version
```

#### Step 2：安装 nvm

```bash
export NVM_DIR="$HOME/.devtools/nodejs/nvm"
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
```

**国内镜像加速 curl**：
```bash
# 如果 GitHub 不可达，使用 gitee 镜像
curl -o- https://gitee.com/mirrors/nvm/raw/master/install.sh | bash
```

#### Step 3：配置 Shell

nvm 的安装脚本会自动写入 Shell 配置，但需确认 `NVM_DIR` 指向 `~/.devtools/nodejs/nvm`。

#### Step 4：选择版本

```
📌 推荐 Node.js 版本：
  1. 22 LTS — 最新长期支持 ⭐
  2. 20 LTS — 当前主流
  3. 18 LTS — 企业兼容
  4. 输入其他版本号
```

```bash
# 国内镜像加速
export NVM_NODEJS_ORG_MIRROR=https://npmmirror.com/mirrors/node

nvm install <version>
nvm use <version>
nvm alias default <version>
```

#### Step 5：安装全局工具

```bash
# npm 镜像（国内）
npm config set registry https://registry.npmmirror.com

# 核心工具
npm install -g yarn pnpm typescript ts-node

# 可选
npm install -g @angular/cli create-react-app vite vue-cli
```

#### Step 6：验证

```bash
node --version
npm --version
pnpm --version
```

---

## 七、语言：C/C++

### 策略

C/C++ 不只有一个版本管理器。策略是按平台最优方案：

| 平台 | 编译器 | 包管理器 | 构建系统 |
|------|--------|----------|----------|
| macOS | Xcode CLT (clang) | Homebrew | CMake |
| Linux (Debian) | gcc/g++ (apt) | apt + vcpkg | CMake |
| Linux (Fedora) | gcc/g++ (dnf) | dnf + vcpkg | CMake |
| Windows | 提示使用 WSL2 | — | — |

#### Step 1：检测

```bash
gcc --version 2>/dev/null || echo "gcc not found"
g++ --version 2>/dev/null || echo "g++ not found"
clang --version 2>/dev/null || echo "clang not found"
cmake --version 2>/dev/null || echo "cmake not found"
make --version 2>/dev/null || echo "make not found"
```

#### Step 2：安装

**macOS:**
```bash
xcode-select --install  # 安装 Command Line Tools（含 clang）
brew install cmake make pkg-config gdb vcpkg
```

**Linux (Debian/Ubuntu):**
```bash
sudo apt update && sudo apt install -y \
  build-essential gcc g++ gdb \
  cmake make pkg-config \
  libssl-dev libcurl4-openssl-dev
```

**Linux (Fedora):**
```bash
sudo dnf groupinstall -y "Development Tools"
sudo dnf install -y gcc gcc-c++ gdb cmake make pkgconfig
```

#### Step 3：安装 vcpkg（跨平台 C/C++ 包管理器）

```bash
git clone https://github.com/Microsoft/vcpkg.git ~/.devtools/cpp/vcpkg
cd ~/.devtools/cpp/vcpkg
./bootstrap-vcpkg.sh
# 可选：添加到 PATH
```

#### Step 4：验证

```bash
gcc --version && g++ --version && cmake --version
```

---

## 八、语言：Rust

### 策略

**唯一选择：rustup**。Rust 官方工具链，业界无争议。

#### Step 1：检测

```bash
command -v rustup && rustup --version
```

#### Step 2：安装

```bash
# 安装到 ~/.devtools/rust/rustup
export RUSTUP_HOME="$HOME/.devtools/rust/rustup"
export CARGO_HOME="$HOME/.devtools/rust/cargo"

curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
```

**国内镜像加速**：
```bash
# 设置中科大镜像后安装
export RUSTUP_DIST_SERVER=https://mirrors.ustc.edu.cn/rust-static
export RUSTUP_UPDATE_ROOT=https://mirrors.ustc.edu.cn/rust-static/rustup
```

#### Step 3：配置 Shell

rustup 自动写入。确认 `~/.cargo/bin` 在 PATH 中。

#### Step 4：安装附加组件

```bash
rustup component add rustfmt clippy rust-analyzer
```

#### Step 5：验证

```bash
rustc --version && cargo --version && rustup show
```

---

## 九、语言：Go

### 策略

**官方二进制 + 手动路径管理**。Go 的版本管理工具（gvm, goenv）还不够成熟且不被核心团队推荐，直接用官方发行版。

#### Step 1：检测

```bash
command -v go && go version
```

#### Step 2：安装

去 `https://go.dev/dl/` 找到最新稳定版，下载对应架构的 tar.gz。

```bash
# 示例：Go 1.22.3, linux/amd64
GO_VERSION="1.22.3"
GO_ARCH="linux-amd64"  # 或 darwin-amd64 / darwin-arm64

# 国内镜像
wget https://golang.google.cn/dl/go${GO_VERSION}.${GO_ARCH}.tar.gz

# 安装到 ~/.devtools/go/
mkdir -p ~/.devtools/go
tar -C ~/.devtools/go -xzf go${GO_VERSION}.${GO_ARCH}.tar.gz
```

#### Step 3：配置环境变量

```bash
# Shell 配置追加（幂等检查后）
export GOROOT="$HOME/.devtools/go/go"
export GOPATH="$HOME/.devtools/go/gopath"
export PATH="$GOROOT/bin:$GOPATH/bin:$PATH"

# Go 模块代理（国内）
export GOPROXY="https://goproxy.cn,direct"
```

#### Step 4：验证

```bash
go version && go env GOROOT
```

---

## 十、语言：Ruby

### 策略

**rbenv**（类比 pyenv）。不用 `apt install ruby` 或 `brew install ruby`。

#### Step 1：检测

```bash
command -v rbenv && rbenv --version
```

#### Step 2：安装 rbenv + ruby-build

```bash
# macOS
brew install rbenv ruby-build

# Linux
git clone https://github.com/rbenv/rbenv.git ~/.devtools/ruby/rbenv
git clone https://github.com/rbenv/ruby-build.git ~/.devtools/ruby/rbenv/plugins/ruby-build
```

#### Step 3：选择版本并安装

```bash
rbenv install --list | tail -20
rbenv install <version>
rbenv global <version>
```

#### Step 4：验证

```bash
ruby --version && gem --version
```

---

## 十一、语言：PHP

### 策略

**phpenv**（类比 pyenv）。不用 `apt install php`。

#### Step 1：检测 → 安装 phpenv → 选择版本 → 安装 → 配置 Composer

```bash
# 安装 phpenv
git clone https://github.com/phpenv/phpenv.git ~/.devtools/php/phpenv
# ... 类似流程
```

#### Composer（PHP 包管理器）

```bash
# 国内镜像
composer config -g repo.packagist composer https://mirrors.aliyun.com/composer/
```

---

## 十二、语言选择向导（未指定语言时）

```
📌 你想配置哪种语言的开发环境？

  A) Python    — 数据科学 / AI / Web 后端
  B) Java      — 企业应用 / Android / 大数据
  C) Node.js   — Web 前端 / 全栈 / 工具脚本
  D) C/C++     — 系统编程 / 算法竞赛 / 嵌入式
  E) Rust      — 系统编程 / WebAssembly / 工具开发
  F) Go        — 云原生 / 微服务 / CLI 工具
  G) Ruby      — Web 开发 (Rails) / 脚本
  H) PHP       — Web 后端 (Laravel)
  I) 一键全装  — 安装以上所有语言（⚠️ 耗时较长）

请输入字母或语言名。
```

---

## 十三、环境变量与 Shell 配置管理

### 写入原则

1. **幂等** — 每次写入前用 `grep -qF "<特征字符串>" "$SHELL_RC"` 检查
2. **带标记** — 每段配置用 `# >>> DevEnv Setup Master: <name> >>>` 和 `# <<< DevEnv Setup Master: <name> <<<` 包裹
3. **可撤销** — 用户可以通过搜索标记删除
4. **末尾追加** — 不修改已有内容，只在文件末尾追加

### 配置模板

```bash
# >>> DevEnv Setup Master: <tool_name> >>>
export TOOL_ROOT="$HOME/.devtools/<category>/<tool>"
export PATH="$TOOL_ROOT/bin:$PATH"
# <additional config>
# <<< DevEnv Setup Master: <tool_name> <<<
```

### 生效方式

安装完成后提示用户：
```
请运行以下命令使配置生效：
  source ~/.zshrc
或重新打开终端。
```

---

## 十四、错误处理矩阵

| 错误场景 | 处理策略 |
|----------|----------|
| `curl` 下载 GitHub 超时 | 自动切换 gitee 镜像或使用代理 |
| `brew` 未安装 (macOS) | 引导安装 Homebrew：`/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"` |
| 编译 Python 失败（缺依赖） | 列出缺失的 `-dev` 包，提示用户安装 |
| 磁盘空间不足 | 警告并建议清理，不继续安装 |
| `sudo` 无权限 | 有些操作需要 sudo（apt install build-essential 等），提前告知用户 |
| SDKMAN 安装后 shell 未识别 | 提示 `source` 后重试 |
| Python 编译极慢 | 提示这是正常的（首次编译需 3-10 分钟），建议用户耐心等待 |
| 架构不兼容（x86_64 binary on arm64） | 检测架构后选择正确的二进制 URL |
| 已有其他版本管理器 | 检测冲突并询问用户如何处理（共存 / 替换 / 取消） |
| 网络完全不通 | 提供离线安装方案（如果有预下载的包）或建议先解决网络问题 |

---

## 十五、禁止事项（红线清单）

以下操作**绝对不允许**出现在本 Skill 的执行过程中：

- ❌ `apt install python3` 或 `brew install python` — 直接用系统包管理器装语言
- ❌ `sudo apt install openjdk-*-jdk` — 用 apt 装 JDK
- ❌ `brew install node` — 用 Homebrew 装 Node.js
- ❌ 去 python.org 手动下载 `.pkg` / `.exe` 安装包让用户自己点
- ❌ 手动 `wget` 一个 `tar.gz` 解压到 `/usr/local`（除非是 Go 这种官方推荐方式）
- ❌ 不加检查直接 `cat >> ~/.zshrc`（幂等写入是铁律）
- ❌ 在未检测系统状态的情况下直接执行安装命令
- ❌ 安装 Anaconda 完整版（700+ 包，浪费空间）—— 只装 Miniconda
- ❌ 忽略用户的现有环境（已有 nvm 还强行再装一个 fnm）
- ❌ 在 Windows 原生 cmd/PowerShell 中操作（引导用户使用 WSL2）

---

## 十六、诊断模式（devenv diagnose）

当用户触发诊断时，输出结构化报告：

```
🔍 开发环境诊断报告 — <timestamp>

📌 系统信息
  OS: <os> <version> | 架构: <arch>
  Shell: <shell> | 配置文件: <path>

📌 语言运行时
  ✅ Python: <version> (via pyenv) | ❌ Python: 未安装
  ✅ Java: <version> (via SDKMAN)
  ✅ Node.js: <version> (via nvm)
  ...

📌 版本管理工具
  ✅ pyenv <version>
  ❌ SDKMAN: 未安装
  ...

📌 关键环境变量
  JAVA_HOME: <path>  ✅ / ⚠️ 未设置
  PYENV_ROOT: <path> ✅

📌 PATH 分析
  ⚠️ /usr/local/bin/python3 在 PATH 中位于 pyenv 之前 → 可能冲突
  ✅ Node.js 路径正确指向 nvm

📌 磁盘空间
  已用: <used> / 总量: <total> | 可用: <free>
```

---

## 十七、导出/导入（devenv export / import）

### 导出

输出一个 JSON，记录当前所有已安装的语言和版本管理工具的版本：

```json
{
  "exported_at": "2025-05-15T10:30:00Z",
  "os": "macos",
  "arch": "arm64",
  "tools": {
    "pyenv": {"version": "2.4.0", "path": "~/.devtools/python/pyenv"},
    "python": {"versions": ["3.11.9", "3.12.3"], "global": "3.11.9"}
  }
}
```

### 导入

读取 JSON，逐个调用 setup 方法恢复到记录的版本。

---

## 十八、自进化协议

本 SKILL.md 允许在以下约束下被 AI 更新：

### 允许的更新类型

| 类型 | 说明 | 需要确认 |
|------|------|----------|
| **版本号更新** | pyenv/SDKMAN/nvm/rustup 等工具的安装脚本 URL 中的版本号 | 否（自动） |
| **新增语言** | 添加新的语言配置章节（如 Zig、Kotlin） | 是（需用户确认结构） |
| **镜像 URL 更新** | 清华/阿里/中科大镜像地址变更 | 否（自动） |
| **推荐版本更新** | Python/Node.js/JDK 推荐版本的更新 | 否（自动，基于 web_search） |
| **用户偏好记录** | 用户说「我以后都用 uv」→ 记录并调整默认分支 | 是（需用户确认） |
| **错误处理补充** | 发现新的常见错误场景 → 追加到错误处理矩阵 | 否 |
| **新增工具** | 为语言新增生态工具（如 Python 新增 rye） | 是 |

### 更新流程

1. **触发**：用户说「更新 Python 版本号」/「检查所有版本是否有更新」/「记录我的偏好」或 AI 在执行时发现已知版本号过时
2. **搜索**：使用 `web_search` 查询最新稳定版本（如「Python latest stable version 2025」）
3. **比对**：与当前 SKILL.md 中的版本号对比
4. **应用**：使用 `edit_file` 或 `multi_edit` 更新对应行
5. **记录**：在本文末尾 `## 更新日志` 追加一条记录

### 禁止的更新

- ❌ 改变核心哲学（如允许用 `apt install python3`）
- ❌ 删除整个语言章节（除非用户明确要求）
- ❌ 修改触发条件的关键词
- ❌ 删除或弱化禁止事项清单
- ❌ 批量重构文件结构（保持文件大小可控，不超过 500 行）

### 用户偏好模型

当用户明确表达偏好时，记录到本文末尾 `## 用户偏好` 区域：

```markdown
## 用户偏好

| 偏好项 | 值 | 记录时间 |
|--------|-----|---------|
| python.manager | uv | 2025-05-15 |
| python.default_version | 3.12 | 2025-05-15 |
| java.distro | temurin | 2025-05-15 |
| nodejs.manager | fnm | 2025-05-15 |
| mirrors.enabled | true | 2025-05-15 |
```

---

## 更新日志

| 日期 | 版本 | 变更 |
|------|------|------|
| 2025-05-15 | 1.0.0 | 初始版本，覆盖 Python/Java/Node.js/C++/Rust/Go/Ruby/PHP |
